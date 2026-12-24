{
  services = {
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
