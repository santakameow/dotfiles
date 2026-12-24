{ inputs, pkgs, ... }:
{
  imports = [
    inputs.noctalia.homeModules.default
    inputs.umbriel.homeModules.default
  ];

  # NixOS provides both packages and starts the session.
  programs.noctalia = {
    enable = true;
    package = null;
    settings = import ./config/noctalia.nix;
  };

  programs.umbriel = {
    enable = true;
    package = null;
    settings = import ./config/umbriel.nix;
  };

  xdg.dataFile."wallpapers/noctalia.png".source = ./config/noctalia.png;

  home.packages = [
    pkgs.kitty
    pkgs.alacritty
    pkgs.flameshot
    pkgs.playerctl
    pkgs.zenity
  ];
}
