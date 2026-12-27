{ pkgs, config, inputs, lib, ... }:
{
  imports = [
    ./disk-config.nix
    ./modules
    inputs.noctalia.nixosModules.default
    inputs.luciole.nixosModules.default
  ];
  networking.hostName = "akane";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Moscow";

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "usbhid"
      "usb_storage"
      "sd_mod"
    ];
  };
  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = true;
  };
  security.rtkit.enable = true;
  users.users.sakanai = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    hashedPasswordFile = config.age.secrets.password.path;
  };
  programs.neovim = {
    enable = true;
    # The pinned nixpkgs wrapper still expects nightly's old desktop filename.
    package = let
      nightly = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in pkgs.symlinkJoin {
      inherit (nightly) pname version passthru meta;
      paths = [ nightly ];
      postBuild = ''
        cd "$out/share/applications"
        mv org.neovim.nvim.desktop nvim.desktop
      '';
    };
    vimAlias = true;
    defaultEditor = true;
  };
  environment.systemPackages = with pkgs; [
    git
    firefox
    nil
    nixd
    nh
    wget
    curl
    xwayland-satellite
  ];
  nix.settings = {
    extra-substituters = [ "https://nix-community.cachix.org" ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    experimental-features = [ "nix-command" "flakes" ];
    # Keep fewer simultaneous downloads competing on the laptop's slow link.
    max-substitution-jobs = 4;
  };
  system.stateVersion = "26.11";

  programs = {
    niri = {
      enable = true;
      useNautilus = false;
    };
    uwsm = {
      enable = true;
      waylandCompositors.niri = {
        prettyName = "Niri";
        binPath = "/run/current-system/sw/bin/niri";
        extraArgs = [ "--session" ];
      };
    };
    noctalia = {
      enable = true;
      systemd = {
        enable = true;
        target = "graphical-session.target";
      };
    };
    luciole.enable = true;
    kdeconnect.enable = true;
  };

  xdg.portal = {
    extraPortals = [ config.programs.luciole.package pkgs.xdg-desktop-portal-gtk ];
    config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "luciole" "gtk" ];
  };

  services = {
    udisks2.enable = true;
    gvfs.enable = true;
    tuned.enable = true;
    upower.enable = true;
    tailscale.enable = true;

    openssh = {
      enable = true;
      openFirewall = false;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    # libinput.enable = true;
    xserver = {
      enable = true;
    #   displayManager.lightdm.enable = true;
    #   desktopManager.xfce.enable = true;
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    displayManager.defaultSession = "niri-uwsm";
    displayManager.sddm = {
      enable = true;
      # wayland.enable = true;
    };
  };

  age.secrets.password.file = ./secrets/password.age;
}
