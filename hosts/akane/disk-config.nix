{
  disko.devices.disk.akane = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-eui.6479a768da500980";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        system = {
          size = "100%";
          content = {
            type = "luks";
            name = "cryptroot";
            content = {
              type = "btrfs";
              mountpoint = "/";
              mountOptions = [ "compress=zstd" ];
            };
          };
        };
      };
    };
  };
}
