{ config, lib, pkgs, ... }:
let
    inherit (config) services;
    keys = "/var/lib/media-keys";
    extras = config.freya.mediaExtras;
in {
    services.audiobookshelf = {
        enable = extras;
        host = "0.0.0.0";
    };
    services.kavita = {
        enable = extras;
        credentials.token_key = "${keys}/kavita";
    };
    services.jellystat = {
        enable = true;
        database.createLocally = true;
        secretFiles.JWT_SECRET = "${keys}/jellystat";
    };

    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
        services.jellystat.settings.JS_PORT
    ] ++ lib.optionals extras [
        services.audiobookshelf.port
        services.kavita.settings.Port
    ];
    users.users.kavita = lib.mkIf extras { extraGroups = [ "media" ]; };
    systemd.tmpfiles.rules = lib.optionals extras [
        "d /srv/media/manga 2750 root media -"
        "d /srv/media/audiobooks 2750 root audiobookshelf -"
    ];
    systemd.services = lib.genAttrs ([ "jellystat" ] ++ lib.optional extras "kavita") (name: {
        requires = [ "media-keys.service" ];
        after = [ "media-keys.service" ];
        # Jellystat 1.1.12's wrapper changes directory out of backend/, breaking ./tasks.
        script = lib.mkIf (name == "jellystat") (lib.mkForce ''
            export JWT_SECRET="$(< "$CREDENTIALS_DIRECTORY/JWT_SECRET")"
            exec ${pkgs.nodejs_24}/bin/node ./server.js
        '');
    }) // {
        media-keys = {
            serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
                StateDirectory = "media-keys";
                StateDirectoryMode = "0700";
                UMask = "0077";
            };
            path = [ pkgs.coreutils ];
            script = ''
                cd "${keys}"
                for key in kavita jellystat; do
                    if [ ! -s "$key" ]; then
                        head -c 64 /dev/urandom | base64 -w0 > "$key.tmp"
                        mv "$key.tmp" "$key"
                    fi
                done
            '';
        };
    };
}
