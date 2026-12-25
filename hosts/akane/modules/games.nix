{ pkgs, ... }:
let
  horizonLauncher = pkgs.appimageTools.wrapType2 rec {
    pname = "horizon-launcher";
    version = "0.2.131";
    src = pkgs.fetchurl {
      url = "https://github.com/horizon-rust/horizon/releases/download/launcher%40${version}/horizon-launcher-linux-x86_64.AppImage";
      hash = "sha256-MBj89mG+A4yR2g1EV9YrA/BQevO82K7WeZHi8VLOcq4=";
    };
    extraPkgs = p: [ p.jdk25 p.vulkan-loader p.wayland p.libxkbcommon ];
  };
in
{
  environment.systemPackages = [
    horizonLauncher
    (pkgs.makeDesktopItem {
      name = "horizon-launcher";
      desktopName = "Horizon Launcher";
      exec = "${horizonLauncher}/bin/horizon-launcher";
      icon = "applications-games";
      categories = [ "Game" ];
    })
  ];

  nixpkgs.config = {
    allowBroken = false;
    allowUnfree = true;
  };
  programs = {
    appimage.enable = true;
    appimage.binfmt = true;
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      gamescopeSession.enable = true;
    };
  };
}
