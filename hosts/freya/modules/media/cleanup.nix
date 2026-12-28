{ config, pkgs, ... }: {
    systemd.services.media-cleanup = {
        description = "Expire media watched by its Seerr requester";
        after = [ "jellyfin.service" "seerr.service" "sonarr.service" "radarr.service" "qbittorrent.service" ];
        serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.python3}/bin/python3 -I ${./cleanup.py} --apply";
            LoadCredential = [
                "seerr:/var/lib/private/jellyseerr/config/settings.json"
                "sonarr:/var/lib/sonarr/.config/NzbDrone/config.xml"
                "radarr:/var/lib/radarr/.config/Radarr/config.xml"
                "qb:${config.age.secrets.qbittorrent.path}"
            ];
            DynamicUser = true;
            SupplementaryGroups = [ "media" ];
            StateDirectory = "media-cleanup";
            UMask = "0077";
            ProtectSystem = "strict";
            ProtectHome = true;
            PrivateTmp = true;
            NoNewPrivileges = true;
            IPAddressDeny = "any";
            IPAddressAllow = "localhost";
            TimeoutStartSec = "10min";
        };
    };
    systemd.timers.media-cleanup = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
            OnCalendar = "hourly";
            Persistent = true;
        };
    };
}
