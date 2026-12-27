{ pkgs, ... }: {
  imports = [
    ./configuration.nix
  ];
  environment.systemPackages = [ pkgs.dix ];


  programs.neovim.enable = true;
}
