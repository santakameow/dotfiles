"""Hourly requester-based cleanup. No mutations unless invoked with --apply."""
import json
import os
import sys
import urllib.parse as url
import urllib.request as http
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from datetime import datetime, timedelta, timezone
from pathlib import Path

APPLY = sys.argv[1:] == ['--apply']
NOW = datetime.now(timezone.utc)
ROOT = Path('/srv/torrents')


def expired(data, since, hours):
    if not (data.get('Played') is True and data.get('PlayCount', 0) > 0
            and data.get('PlaybackPositionTicks') == 0 and data.get('LastPlayedDate')):
        return False
    last = datetime.fromisoformat(data['LastPlayedDate'])
    return all(datetime.fromisoformat(t) <= last for t in since) and NOW - last >= timedelta(hours=hours)


def client(base, headers, form=False):
    opener = http.build_opener(http.HTTPCookieProcessor())

    def call(path, body=None, method=None):
        data = None
        if body is not None:
            data = (url.urlencode(body) if form else json.dumps(body)).encode()
        req = http.Request(base + path, data, headers, method=method)
        with opener.open(req, timeout=20) as response:
            raw = response.read()
        if raw and raw.strip() not in (b'Ok.', b'Ok'):
            return json.loads(raw)
    return call


def candidates(se, jf, arr):
    requests = []
    while True:
        page = se(f'request?take=50&skip={len(requests)}')
        requests.extend(page['results'])
        if len(requests) >= page['pageInfo']['results']:
            break
        if not page['results']:
            raise RuntimeError('Incomplete Seerr request list')
    playing = {s['NowPlayingItem']['Id'] for s in jf('Sessions') if s.get('NowPlayingItem')}
    for r in requests:
        m = r['media']
        if r['status'] not in (2, 5) or r.get('is4k') or m['mediaType'] not in ('movie', 'tv'):
            continue
        mid, aid = m.get('jellyfinMediaId'), m.get('externalServiceId')
        if not mid or not aid or not r.get('requestedBy'):
            continue
        uid = se('user/' + str(r['requestedBy']['id'])).get('jellyfinUserId')
        film = m['mediaType'] == 'movie'
        app = 'radarr' if film else 'sonarr'
        api = arr[app]
        items = {}
        if uid:
            query = (f'Users/{uid}/Items?Ids={mid}' if film else f'Shows/{mid}/Episodes?userId={uid}')
            for i in jf(query + '&Fields=Path,ProviderIds,MediaSources')['Items']:
                if i.get('Path') and len(i.get('MediaSources', [])) == 1:
                    items[i['Path']] = i
        if film:
            movie = api(f'movie/{aid}')
            if not movie.get('hasFile') or movie['tmdbId'] != m['tmdbId']:
                continue
            files = [movie['movieFile']]
        else:
            if api(f'series/{aid}')['tvdbId'] != m.get('tvdbId'):
                continue
            seasons = {s['seasonNumber'] for s in r['seasons'] if s['status'] in (2, 5)}
            episodes = defaultdict(list)
            for e in api(f'episode?seriesId={aid}'):
                if e.get('episodeFileId'):
                    episodes[e['episodeFileId']].append(e)
            files = api(f'episodefile?seriesId={aid}')
        for f in files:
            path = Path(f['path'])
            roots = ['movies'] if film else ['anime', 'shows']
            if not any(path.resolve().is_relative_to('/srv/media/' + root) for root in roots):
                continue
            item = items.get(str(path), {})
            if not film:
                linked = episodes[f['id']]
                if len(linked) != 1 or linked[0]['seasonNumber'] not in seasons:
                    continue
                ep = linked[0]
                if (item.get('ParentIndexNumber'), item.get('IndexNumber')) != (ep['seasonNumber'], ep['episodeNumber']):
                    item = {}
            due = bool(item) and item['Id'] not in playing and expired(
                item.get('UserData', {}), [r['createdAt'], f['dateAdded']], 72 if film else 48)
            yield app, path, f['id'], aid if film else ep['id'], due


def identity(path):
    st = path.stat()
    return [st.st_dev, st.st_ino, st.st_size, st.st_mtime_ns]


def manifest(qb, torrent):
    entries = {}
    for f in qb('torrents/files?hash=' + torrent['hash']):
        p = ROOT / f['name']
        if (p.resolve() != p or not p.is_relative_to(ROOT) or not p.is_file()
                or f['progress'] != 1 or p.stat().st_size != f['size']):
            return {}
        entries[str(p)] = identity(p)
    return entries


def save(file, done):
    tmp = file.with_suffix('.tmp')
    tmp.write_text(json.dumps(done))
    tmp.replace(file)


def clean(rows, arr, qb, state):
    # Ambiguous ownership (multiple requests) never authorizes removal.
    counts = Counter(row[1] for row in rows)
    due = {p: (a, fid, target) for a, p, fid, target, ok in rows if ok and counts[p] == 1}
    print(f'apply={APPLY} checked={len(rows)} due={len(due)}')
    done = json.loads(state.read_text()) if state.exists() else {}
    torrents = []
    for t in qb('torrents/info'):
        if t['category'] not in arr or Path(t['save_path']) != ROOT or t['progress'] != 1:
            continue
        entries = manifest(qb, t)
        if entries:
            torrents.append((t, entries))
    for p, (app, fid, target) in due.items():
        if not p.is_file() or p.is_symlink():
            continue
        stamp = identity(p)
        sources = [(t['hash'], src) for t, files in torrents if t['category'] == app
                   for src, sig in files.items() if sig == stamp]
        if p.stat().st_nlink != 1 + len(sources) or len(sources) > 1:
            continue
        print('eligible', app, fid, p.name)
        if not APPLY:
            continue
        api = arr[app]
        movie = app == 'radarr'
        endpoint = ('moviefile/' if movie else 'episodefile/') + str(fid)
        if api(endpoint)['path'] != str(p) or identity(p) != stamp:
            continue
        if movie:
            api('movie/editor', {'movieIds': [target], 'monitored': False}, 'PUT')
        else:
            api('episode/monitor', {'episodeIds': [target], 'monitored': False}, 'PUT')
        current = api(('movie/' if movie else 'episode/') + str(target))
        if current['monitored'] or current.get('movieFileId' if movie else 'episodeFileId') != fid:
            continue
        api(endpoint, method='DELETE')
        if not p.exists():
            print('removed library file', app, fid)
            for key, src in sources:
                done.setdefault(key, {})[src] = stamp
                save(state, done)
    # A season stays seeded until every file is accounted for. No recursive filesystem deletes.
    for t, files in torrents:
        key = t['hash']
        if done.get(key) != files or not APPLY:
            continue
        if any(Path(src).stat().st_nlink != 1 for src in files) or manifest(qb, t) != files:
            continue
        qb('torrents/delete', {'hashes': key, 'deleteFiles': 'true'})
        print('removed completed torrent', key[:10])
        del done[key]
        save(state, done)


def main():
    creds = Path(os.environ['CREDENTIALS_DIRECTORY'])
    config = json.loads((creds / 'seerr').read_text())
    se = client('http://127.0.0.1:5055/api/v1/', {'X-Api-Key': config['main']['apiKey']})
    token = config['jellyfin']['apiKey']
    jf = client('http://127.0.0.1:8096/movies/', {'Authorization':
        f'MediaBrowser Client="Freya", Device="Freya", DeviceId="cleanup", Version="1", Token="{token}"'})
    arr = {a: client(f'http://127.0.0.1:{port}/api/v3/', {
        'X-Api-Key': ET.parse(creds / a).findtext('ApiKey'), 'Content-Type': 'application/json'})
        for a, port in [('sonarr', 8989), ('radarr', 7878)]}
    qb = client('http://127.0.0.1:8081/api/v2/', {'Referer': 'http://127.0.0.1:8081/'}, True)
    qb('auth/login', {'username': 'admin', 'password': (creds / 'qb').read_text().strip()})
    try:
        clean(list(candidates(se, jf, arr)), arr, qb, Path(os.environ['STATE_DIRECTORY']) / 'done.json')
    finally:
        qb('auth/logout', {})


if __name__ == '__main__':
    main()
