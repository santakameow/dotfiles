{ config, lib, ... }:
let
    inherit (config) services;
    site = title: port: {
        inherit title;
        url = "http://${config.networking.hostName}:${toString port}/";
        check-url = "http://127.0.0.1:${toString port}/";
    };
in {
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ services.glance.settings.server.port ];

    services.glance = {
        enable = true;
        settings = {
            server = {
                host = "0.0.0.0";
                port = 7575;
            };
            theme = {
                background-color = "0 0 7";
                primary-color = "0 0 67";
                positive-color = "0 0 67";
                negative-color = "0 0 100";
            };
            pages = [{
                name = "Freya";
                width = "slim";
                columns = [{
                    size = "full";
                    widgets = [{
                        type = "monitor";
                        title = "Media services";
                        cache = "30s";
                        sites = [
                            {
                                title = "Jellyfin";
                                url = "https://freya.sakanai.dev/movies/";
                                check-url = "http://127.0.0.1:8096/movies/health";
                            }
                            {
                                title = "Seerr";
                                url = "https://freya.sakanai.dev/seerr/";
                                check-url = "http://127.0.0.1:${toString services.seerr.port}/api/v1/status";
                            }
                            (site "Sonarr" services.sonarr.settings.server.port)
                            (site "Radarr" services.radarr.settings.server.port)
                            (site "Prowlarr" services.prowlarr.settings.server.port)
                            (site "Bazarr" services.bazarr.settings.general.port)
                            (site "qBittorrent" services.qbittorrent.webuiPort)
                        ] ++ lib.optionals config.freya.mediaExtras [
                            (site "Navidrome" services.navidrome.settings.Port)
                            (site "Shoko" 8111)
                            (site "Jellystat" services.jellystat.settings.JS_PORT)
                            (site "Audiobookshelf" services.audiobookshelf.port)
                            (site "Kavita" services.kavita.settings.Port)
                        ];
                    }];
                }];
            }];
        };
    };
}
