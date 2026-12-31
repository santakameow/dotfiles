{
  users.users.username = {
    isNormalUser = true;
    openssh.authorizedKeys.keys = [
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.username = {
      home.stateVersion = "26.05";
      programs.bash.enable = true;
    };
  };
}
