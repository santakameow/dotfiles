let
  jellyPort = 8096;
in
{ config, ... }: {
  services = {
    jellyfin = {
      enable = true;
      openFirewall = false;
    };
    qbittorrent = {
      enable = true;
      webuiPort = 8081;
      torrentingPort = 37675;
      configFile = config.age.secrets.qbittorrent-config.path;
    };
  };

  networking.firewall = {
    # public torrenting
    allowedTCPPorts = [ 37675 ];
    allowedUDPPorts = [ 37675 ];

    interfaces.tailscale0.allowedTCPPorts = [
      8081 # qbittorrent webui
      jellyPort
    ];
  };

  services.caddy.virtualHosts."freya.sakanai.dev".extraConfig = ''
    redir /jelly /jelly/ 308

    handle /jelly/* {
      reverse_proxy 127.0.0.1:${toString jellyPort}
    }
  '';

  users.groups.media.members = [
    "qbittorrent"
    "jellyfin"
  ];

  # declare a folder for qbittorrent and jellyfin
  systemd.tmpfiles.rules = [
    #  type path       mode owner       group age
    "d    /srv/media 0750 qbittorrent media -"
  ];

  age.secrets.qbittorrent-config = {
    file = ../secrets/qbittorrent-config.age;
    owner = "qbittorrent";
  };
}
