{ inputs, pkgs, ... }:
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # NixOS starts Noctalia with the graphical session.
  programs.noctalia = {
    enable = true;
    package = null;
    settings = import ./config/noctalia.nix;
  };

  xdg.configFile."niri/config.kdl".source = ./config/niri.kdl;

  xdg.dataFile."wallpapers/noctalia.png".source = ./config/noctalia.png;

  home.packages = [
    pkgs.kitty
    pkgs.alacritty
    pkgs.flameshot
    pkgs.playerctl
    pkgs.zenity
  ];
}
