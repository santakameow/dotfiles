{ inputs, pkgs, ... }:
let
  pname = "anytype";
  version = "0.57.7";
  src = pkgs.fetchurl {
    url = "https://github.com/anyproto/anytype-ts/releases/download/v${version}/Anytype-${version}.AppImage";
    hash = "sha256-hO5sZ9guoIyeOWFv6QV8Ldet1xYyePueyMkDYd3hXV8=";
  };
  contents = pkgs.appimageTools.extract { inherit pname version src; };
  anytype = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -Dm644 ${contents}/anytype.desktop $out/share/applications/anytype.desktop
      sed -i 's|^Exec=.*|Exec=anytype %U|' $out/share/applications/anytype.desktop
      cp -r ${contents}/usr/share/icons $out/share/
    '';
  };
in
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
    anytype
    pkgs.ghostty
    pkgs.playerctl
    pkgs.zenity
  ];
}
