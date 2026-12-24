{ pkgs, ... }: {
  imports = [
    ./configuration.nix
  ];
  environment.systemPackages = [ pkgs.dix ];
}
