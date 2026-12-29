{ config, lib, pkgs, ... }:
let
    inherit (config) services;
    # Let Bazarr create subtitles alongside new imports without granting
    # write access to the streaming services.
    video = name: owner: [
        "d /srv/media/${name} 2750 ${owner} media -"
        "a+ /srv/media/${name} - - - - u:bazarr:rwx,d:u:bazarr:rwx"
    ];
in {
    services.prowlarr.enable = true;
    services.navidrome = {
        enable = config.freya.mediaExtras;
        settings = {
            Address = "0.0.0.0";
            MusicFolder = "/srv/media/music";
        };
    };
    services.seerr = {
        enable = true;
        package = pkgs.seerr.overrideAttrs (old: {
            postPatch = (old.postPatch or "") + ''
                python3 ${./seerr.py}
            '';
            postInstall = old.postInstall + ''
                cp next.config.mjs "$out/share/"
            '';
        });
    };
    services.sonarr.enable = true;
    services.radarr.enable = true;
    services.bazarr.enable = true;
    services.shoko.enable = config.freya.mediaExtras;

    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
        services.prowlarr.settings.server.port
        services.sonarr.settings.server.port
        services.radarr.settings.server.port
        services.bazarr.settings.general.port
    ] ++ lib.optionals config.freya.mediaExtras [
        8111 # Shoko
        services.navidrome.settings.Port
    ];

    systemd.services = lib.genAttrs ([ "sonarr" "radarr" "bazarr" ] ++ lib.optional config.freya.mediaExtras "shoko") (_: {
        serviceConfig.SupplementaryGroups = [ "media" ];
    });
    systemd.tmpfiles.rules = [
        "d /srv/media 0755 root root -"
        # Navidrome's NixOS module creates its own MusicFolder.
    ] ++ video "movies" "radarr" ++ video "shows" "sonarr" ++ video "anime" "sonarr";
}
