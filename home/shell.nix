{
  programs = {
    bash = {
      enable = true;
      enableCompletion = true;
      shellAliases = {
        vim = "nvim";
      };
      initExtra = ''
        if [ -f "$HOME/.cargo/env" ]; then
          source "$HOME/.cargo/env"
        fi
      '';
    };

    zoxide = {
      enable = true;
      enableBashIntegration = true;
      options = [ "--cmd cd" ];
    };

    fzf = {
      enable = true;
      enableBashIntegration = true;
    };

    starship = {
      enable = true;
      enableBashIntegration = true;
    };

    eza = {
      enable = true;
      enableBashIntegration = true;
      icons = "always";
    };

    devenv = {
      enable = true;
      enableBashIntegration = true;
    };
  };
}
