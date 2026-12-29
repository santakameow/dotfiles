{ config, ... }:
{
  # Android TV uses the laptop's existing tunnel, not a general-purpose proxy.
  networking.firewall.interfaces.wlp2s0.allowedTCPPorts = [ 8096 ];

  services = {
    caddy = {
      enable = true;
      virtualHosts."http://:8096".extraConfig = ''
        @tv {
          remote_ip 192.168.1.0/24
          path /movies /movies/*
        }
        handle @tv {
          reverse_proxy https://freya.sakanai.dev {
            header_up Host freya.sakanai.dev
          }
        }
        handle {
          respond 404
        }
      '';
      virtualHosts."http://localhost".extraConfig = ''
        bind 127.0.0.1 [::1]
        reverse_proxy 127.0.0.1:${toString config.services.glance.settings.server.port}
      '';
    };

    glance = {
      enable = true;
      settings = {
        server = {
          host = "127.0.0.1";
          port = 7575;
        };
        # Noctalia Monochrome, in Glance's HSL format.
        theme = {
          background-color = "0 0 7";
          primary-color = "0 0 67";
          positive-color = "0 0 67";
          negative-color = "0 0 100";
        };
        pages = [
          {
            name = "Akane";
            width = "slim";
            columns = [
              {
                size = "full";
                widgets = [
                  {
                    type = "monitor";
                    title = "Local services";
                    cache = "30s";
                    sites = [
                      {
                        title = "qBittorrent";
                        url = "http://127.0.0.1:${toString config.services.qbittorrent.webuiPort}/";
                      }
                      {
                        title = "Syncthing";
                        url = "http://${config.services.syncthing.guiAddress}/";
                      }
                    ];
                  }
                ];
              }
            ];
          }
        ];
      };
    };

    syncthing = {
      enable = true;
      openDefaultPorts = true;
      group = "sync";
    };
    qbittorrent = {
      enable = true;
      group = "torrents";
      # user = "sakanai";
    };
  };

  users.groups.torrents = { };
  users.groups.sync = { };

  users.users.sakanai.extraGroups = [
    "sync"
    "torrents"
  ];

  systemd.tmpfiles.rules = [
    # shared folder for syncthing so any user can access synced folders
    "d /srv/sync 2775 syncthing sync -"
    # shared folder for torrents
    "d /srv/torrents 2775 qbittorrent torrents -"
  ];

  # syncthing would create a file with umask that removes group write
  systemd.services.syncthing.serviceConfig.UMask = "0002";
  systemd.services.qbittorrent.serviceConfig.UMask = "0002";
}
