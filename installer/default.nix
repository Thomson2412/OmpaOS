{
  lib,
  modulesPath,
  ompaos,
  pkgs,
  ...
}:
let
  install-ompaos = pkgs.writeShellApplication {
    name = "install-ompaos";
    runtimeInputs = with pkgs; [
      coreutils
      nixos-install
      util-linux
    ];
    text = ''
      if [[ $EUID -ne 0 ]]; then
        echo "Run this as root: sudo install-ompaos /dev/DISK" >&2
        exit 1
      fi

      if [[ $# -ne 1 || ! -b "''${1:-}" || "$(lsblk -dno TYPE "$1")" != disk ]]; then
        echo "Usage: sudo install-ompaos /dev/DISK"
        echo
        lsblk -do NAME,SIZE,MODEL,TRAN,TYPE
        exit 1
      fi
      disk=$(realpath "$1")

      if [[ ! -d /sys/firmware/efi ]]; then
        echo "This computer was not started in UEFI mode; change that in its firmware settings." >&2
        exit 1
      fi
      if [[ -n "$(lsblk -no MOUNTPOINTS "$disk" | tr -d '[:space:]')" ]]; then
        echo "$disk is in use (is it the USB stick?)." >&2
        exit 1
      fi

      lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL "$disk"
      echo
      read -rp "EVERYTHING on $disk will be erased. Type 'yes' to continue: " answer
      [[ "$answer" == yes ]] || exit 1

      ln -sfn "$disk" ${ompaos.config.disko.devices.disk.main.device}
      ${ompaos.config.system.build.diskoScript}
      nixos-install --system ${ompaos.config.system.build.toplevel} \
        --no-root-passwd --no-channel-copy

      echo
      echo "Done. Remove the USB stick and restart with: sudo reboot"
    '';
  };
in
{
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

  networking.hostName = "ompaos-installer";
  image.baseName = lib.mkForce "ompaos-installer";
  # Much faster to build than the default, for a slightly bigger image.
  isoImage.squashfsCompression = "zstd -Xcompression-level 6";

  environment.systemPackages = [ install-ompaos ];
  services.getty.helpLine = lib.mkAfter ''

    To install OmpaOS on this computer, run `sudo install-ompaos`.
  '';
}
