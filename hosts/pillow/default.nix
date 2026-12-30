{ pkgs, modulesPath, ... }:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
  nixpkgs.hostPlatform = "x86_64-linux";
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  boot.initrd.availableKernelModules = [ "ehci_pci" "ahci" "usb_storage" "sd_mod" "sr_mod" ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.loader.grub = {
    enable = true;
    device = "/dev/disk/by-id/ata-WDC_WD5000BPVT-22HXZT3_WD-WX11E61RJ054";
    configurationLimit = 5;
  };
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/8a178a08-7b00-4c74-8bfe-7d0dfb4d4c91";
    fsType = "ext4";
  };

  networking.hostName = "pillow";
  networking.networkmanager.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAdlcjFtISF+IZ8I6+G48VcpsaCbTNpdzX7TfX+MIrPe"
  ];

  services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";
  zramSwap.enable = true;
  services.smartd.enable = true;
  environment.systemPackages = with pkgs; [ 
    btop
    smartmontools
    tmux
    vim
  ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = "26.05";
}
