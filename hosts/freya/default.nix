{ pkgs, ... }: {
  imports = [
    ./configuration.nix
    ./users.nix
  ];
  environment.systemPackages = [ pkgs.dix ];


  programs.neovim.enable = true;
}
