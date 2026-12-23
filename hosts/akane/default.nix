{ pkgs, config, ... }:
{
  imports = [ ./disk-config.nix ];
  networking.hostName = "akane";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Moscow";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "usbhid" "usb_storage" "sd_mod" ];
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  services.libinput.enable = true;
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;
    desktopManager.xfce.enable = true;
  };
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  users.users.sakanai = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    hashedPasswordFile = config.age.secrets.password.path;
  };
  programs.neovim = {
    enable = true;
    vimAlias = true;
  };
  environment.systemPackages = with pkgs; [ git firefox ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = "26.11";

  services.openssh = {
    enable = true;
    openFirewall = false;
    listenAddresses = [ { addr = "127.0.0.1"; port = 22; } ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  age.secrets.password.file = ./secrets/password.age;
}
