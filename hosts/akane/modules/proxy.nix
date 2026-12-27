{ config, lib, ... }:
let
  ready = builtins.pathExists ../secrets/ph-one.age && builtins.pathExists ../secrets/ph-two.age
    && builtins.pathExists ../secrets/ph-three.age;
in {
  warnings = lib.optional (!ready) "Akane: ph disabled until all three encrypted subscription files exist.";
  age.secrets = lib.mkIf ready {
    ph-one.file = ../secrets/ph-one.age;
    ph-two.file = ../secrets/ph-two.age;
    ph-three.file = ../secrets/ph-three.age;
  };
  networking.firewall.trustedInterfaces = lib.optional ready "ph-tun";
  services.ph = {
    enable = ready;
    subscription = {
      enable = true;
      sources = [
        { name = "one"; prefix = "one-"; urlFile = "/run/agenix/ph-one"; }
        { name = "two"; prefix = "two-"; urlFile = "/run/agenix/ph-two"; }
        { name = "three"; prefix = "three-"; urlFile = "/run/agenix/ph-three"; }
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
