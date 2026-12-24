{ pkgs, config, ... }:
{
  imports = [
    ./disk-config.nix
    ./modules
  ];
  networking.hostName = "akane";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Moscow";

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
  ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = "26.11";

  programs = {
    hyprland.enable = true;
    noctalia.enable = true;
    kdeconnect.enable = true;
  };
  services = {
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

    libinput.enable = true;
    xserver = {
      enable = true;
      displayManager.lightdm.enable = true;
      desktopManager.xfce.enable = true;
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

  };

  age.secrets.password.file = ./secrets/password.age;
}
