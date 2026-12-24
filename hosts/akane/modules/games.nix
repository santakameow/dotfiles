{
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
