{
  config,
  pkgs,
  inputs,
  ...
}:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "sakanai";
  home.homeDirectory = "/home/sakanai";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.11"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello
    pkgs.pi-coding-agent
    pkgs.zed-editor
    pkgs.keepassxc
    pkgs.mpv
    pkgs.syncplay
    inputs.helium.packages."${pkgs.stdenv.hostPlatform.system}".helium
    # Tell Discord's new loader where Nix stages the bundled modules.
    (pkgs.discord.override {
      unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          info="$out/opt/Discord/resources/build_info.json"
          ${pkgs.jq}/bin/jq --arg root "$out/opt/Discord/modules" \
            '.localModulesRoot = $root | .disableUpdater = true' "$info" > "$info.tmp"
          mv "$info.tmp" "$info"
        '';
      });
    })

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  xdg.configFile = {
    # Leave the directory writable for vim.pack's local lockfile.
    "nvim" = {
      source = ./config/nvim;
      recursive = true;
    };
  };

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/sakanai/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    GOBIN = "$HOME/.local/bin";
    JAVA_HOME = "$HOME/opt/java";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/opt/java/bin"
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "santakameow";
      email = "sakanai@cum.army";
    };
  };
}
