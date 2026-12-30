{ config, pkgs, ... }:
let
    port = 8090;
    # MatriX.152 ships a UI pointing at the developer's LAN instead of its own API.
    torrserver = pkgs.torrserver.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
            cp ${./playback.go} server/web/api/playback.go
            substituteInPlace server/web/api/torrents.go \
                --replace-fail 'c.JSON(200, tor.Status())' 'st := tor.Status(); c.JSON(200, st)' \
                --replace-fail 'c.JSON(200, st)' 'grantPlayback(c, st.Hash); c.JSON(200, st)'
            substituteInPlace server/web/api/stream.go \
                --replace-fail 'if notAuth {' 'if notAuth && !allowedPlayback(c) { c.Header("WWW-Authenticate", "Basic"); c.AbortWithStatus(401); return }; if notAuth {'
            substituteInPlace server/web/pages/template/pages/static/js/main.*.js \
                --replace-fail '"http://192.168.77.7:8090"' \
                    'window.location.origin+window.location.pathname.replace(/\/$/, "")'
        '';
    });
in {
    age.secrets.torrserver.file = ../secrets/torrserver.age;
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ port ];

    services.caddy.virtualHosts."freya.sakanai.dev".logFormat = null;
    services.caddy.virtualHosts."freya.sakanai.dev".extraConfig = ''
        redir /torrents /torrents/ 308
        handle_path /torrents/* {
            # Let TorrServer answer browser CORS preflights before Basic auth.
            @needsAuth {
                not method OPTIONS
                not {
                    method GET HEAD
                    path /stream/*
                }
            }
            forward_auth @needsAuth 127.0.0.1:${toString port} {
                uri /
            }
            reverse_proxy 127.0.0.1:${toString port} {
                header_up X-Playback-IP {remote_host}
            }
        }
        handle {
            respond 404
        }
    '';

    systemd.services.torrserver = {
        description = "TorrServer";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        restartTriggers = [ config.age.secrets.torrserver.file ];
        preStart = ''
            # The generated password uses only URL-safe base64 characters.
            password="$(< "$CREDENTIALS_DIRECTORY/password")"
            [[ "$password" =~ ^[A-Za-z0-9_-]{32}$ ]] || exit 1
            printf '{"sakanai":"%s"}\n' "$password" > "$RUNTIME_DIRECTORY/accs.db"
            ln -sfn "$RUNTIME_DIRECTORY/accs.db" "$STATE_DIRECTORY/accs.db"
        '';
        serviceConfig = {
            LoadCredential = "password:${config.age.secrets.torrserver.path}";
            RuntimeDirectory = "torrserver";
            RuntimeDirectoryMode = "0700";
            UMask = "0077";
            ExecStart = "${torrserver}/bin/torrserver --port ${toString port} --path /var/lib/torrserver --dontkill --httpauth";
            DynamicUser = true;
            StateDirectory = "torrserver";
            WorkingDirectory = "/var/lib/torrserver";
            Restart = "on-failure";
            RestartSec = 5;
            ProtectHome = true;
            ProtectSystem = "strict";
            PrivateTmp = true;
            NoNewPrivileges = true;
            MemoryMax = "1200M";
        };
    };
}
