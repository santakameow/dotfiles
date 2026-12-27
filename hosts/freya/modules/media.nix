{ ... }:
let
    downloads = "/srv/torrents";
    incomplete = "/srv/torrents-incomplete";
in {
    services.caddy.virtualHosts."freya.sakanai.dev" = {
        logFormat = null;
        extraConfig = ''
            redir /movies /movies/ 308
            handle /movies/* {
                reverse_proxy 127.0.0.1:8096
            }
            handle {
                respond 404
            }
        '';
    };

    services.jellyfin.enable = true;
    # Jellyfin stores Base URL /movies and the monitored Videos library in its state.

    services.qbittorrent = {
        enable = true;
        webuiPort = 8081;
        extraArgs = [ "--confirm-legal-notice" ];
    };

    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8081 ];

    users.groups.media = {};
    users.users.jellyfin.extraGroups = [ "media" ];
    users.users.qbittorrent.extraGroups = [ "media" ];
    systemd.tmpfiles.rules = [
        "d ${downloads} 2750 qbittorrent media -"
        "d ${incomplete} 2700 qbittorrent media -"
    ];

    # Seed once: serverConfig would reset the Web UI password on restart.
    systemd.services.qbittorrent = {
        serviceConfig.UMask = "0027";
        preStart = ''
            conf=/var/lib/qBittorrent/qBittorrent/config/qBittorrent.conf
            if [ ! -e "$conf" ]; then
                cat > "$conf" <<'EOF'
            [BitTorrent]
            Session\DefaultSavePath=${downloads}
            Session\TempPath=${incomplete}
            Session\TempPathEnabled=true
            EOF
            fi
        '';
    };
}
