"""Build Seerr's Next.js UI for /seerr; leave server-side loopback URLs intact."""
from pathlib import Path
import re


def replace(file, old, new):
    path = Path(file)
    source = path.read_text()
    if old not in source:
        raise ValueError(f'Seerr changed: missing {old!r} in {path}')
    path.write_text(source.replace(old, new))


replace('next.config.mjs', 'const nextConfig = {', """const nextConfig = {
  basePath: '/seerr',
  skipTrailingSlashRedirect: true,""")
replace('seerr-api.yml', '{server}/api/v1', '{server}/seerr/api/v1')
replace('src/pages/_app.tsx', "Location: '/", "Location: '/seerr/")
replace('src/context/UserContext.tsx', "location.href = '/login'", "location.href = '/seerr/login'")

# Next handles Link and router calls but not literal browser requests. Match
# only root-relative strings, not imports or absolute SSR requests.
assets = '|'.join(re.escape(p.name) for p in Path('public').iterdir())
url = re.compile(r'''(?<=["'`])/(?=(?:api/v1|api-docs|imageproxy|avatarproxy|''' + assets + r''')(?:/|["'`?#]))''')
for path in [*Path('src').rglob('*.ts'), *Path('src').rglob('*.tsx'), Path('public/sw.js'), Path('public/offline.html')]:
    source = path.read_text()
    patched = url.sub('/seerr/', source)
    if patched != source:
        path.write_text(patched)

for route in ['auth', 'settings/index', 'user/index']:
    replace(f'server/routes/{route}.ts', '`/avatarproxy/', '`/seerr/avatarproxy/')
