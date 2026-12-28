{ config, ... }:
let
    torrentPort = 48692;
    downloads = "/srv/torrents";
    incomplete = "/srv/torrents-incomplete";
in {
    imports = [ ./media/options.nix ./media/library.nix ./media/extras.nix ./media/cleanup.nix ];

    services.caddy.virtualHosts."freya.sakanai.dev" = {
        logFormat = null;
        extraConfig = ''
            redir /movies /movies/ 308
            handle /movies/* {
                reverse_proxy 127.0.0.1:8096
            }
            handle {
                reverse_proxy 127.0.0.1:${toString config.services.seerr.port}
            }
        '';
    };

    services.jellyfin.enable = true;
    # Jellyfin stores Base URL /movies and libraries under /srv/media in its state.

    age.secrets.qbittorrent.file = ./secrets/qbittorrent.age;

    services.qbittorrent = {
        enable = true;
        webuiPort = 8081;
        torrentingPort = torrentPort;
        extraArgs = [ "--confirm-legal-notice" ];
    };

    networking.firewall.interfaces = {
        ens3.allowedTCPPorts = [ torrentPort ];
        ens3.allowedUDPPorts = [ torrentPort ];
        tailscale0.allowedTCPPorts = [ 8081 ];
    };

    users.groups.media = {};
    users.users.jellyfin.extraGroups = [ "media" ];
    users.users.qbittorrent.extraGroups = [ "media" ];
    systemd.tmpfiles.rules = [
        "d ${downloads} 2750 qbittorrent media -"
        "d ${incomplete} 2700 qbittorrent media -"
        # Protected hardlinks require read/write on the source. Renames retain ACLs.
        "a+ ${downloads} - - - - d:u:radarr:rwx,d:u:sonarr:rwx,d:g::r-x,d:o::---"
        "a+ ${incomplete} - - - - d:u:radarr:rwx,d:u:sonarr:rwx,d:g::r-x,d:o::---"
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
