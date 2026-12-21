{
  imports = [
    ./home.nix
    ./shell.nix
  ];

  xdg.configFile = {
    "nvim".source = ./config/nvim;
  };

}
