# One disk: a boot partition, and ext4 for the rest.
# install-ompaos points the device symlink at the chosen disk. Once installed,
# the system finds its partitions by label, so it works on any disk.
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/ompaos-target";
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
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
