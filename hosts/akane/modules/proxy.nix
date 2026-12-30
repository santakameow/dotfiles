{ config, lib, ... }:
let
  secrets = {
    ph-one.file = ../../../shared/secrets/ph-one.age;
    ph-two.file = ../../../shared/secrets/ph-two.age;
    ph-three.file = ../../../shared/secrets/ph-three.age;
  };
  ready = builtins.all (secret: builtins.pathExists secret.file) (builtins.attrValues secrets);
in {
  warnings = lib.optional (!ready) "Akane: ph disabled until all three encrypted subscription files exist.";
  age.secrets = lib.mkIf ready secrets;
  networking.firewall.trustedInterfaces = lib.optional ready "ph-tun";
  services.ph = {
    enable = ready;
    subscription = {
      enable = true;
      sources = lib.optionals ready [
        { name = "one"; prefix = "one-"; urlFile = config.age.secrets.ph-one.path; }
        { name = "two"; prefix = "two-"; urlFile = config.age.secrets.ph-two.path; }
        { name = "three"; prefix = "three-"; urlFile = config.age.secrets.ph-three.path; }
      ];
    };
    settings = {
      inbounds = [
        { type = "mixed"; listen = "127.0.0.1"; listen_port = 1080; }
        {
          type = "tun";
          interface_name = "ph-tun";
          address = [ "172.19.0.1/30" "fdfe:dcba:9876::1/126" ];
          auto_route = true;
          strict_route = true;
        }
      ];
      dns = {
        servers = [
          { type = "udp"; tag = "bootstrap"; server = "1.1.1.1"; }
          { type = "https"; tag = "remote"; server = "1.1.1.1"; detour = "proxy"; }
        ];
        final = "remote";
      };
      route = {
        auto_detect_interface = true;
        default_domain_resolver = "bootstrap";
        rules = [ { port = 53; action = "hijack-dns"; } ];
        final = "proxy";
      };
    };
  };
}
