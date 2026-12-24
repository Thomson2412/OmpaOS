# OmpaOS

Best simple OS for the Ompas: NixOS 26.11 with GNOME, Google Chrome, Bitwarden
and Tailscale.

| Path | What |
| --- | --- |
| `hosts/ompaos/` | This computer: hostname and which modules it uses |
| `modules/` | The system itself: base, desktop, disk layout, photo import, remote access, updates, users |
| `installer/` | The USB installer |

There is one account, `oma`, which can use `sudo`. The first password is
`changeme`. Logging in over SSH, as `oma` or `root`, only works with a key listed in
`modules/users.nix`.

The computer must support UEFI. The disk is not encrypted.

## Install

**This erases the whole disk.**

```sh
nix build .#iso
lsblk   # find the USB stick
sudo dd if=result/iso/ompaos-installer.iso of=/dev/USB_STICK bs=4M status=progress conv=fsync
```

Start the computer from the stick with Secure Boot turned off, then run:

```sh
sudo install-ompaos            # lists the disks
sudo install-ompaos /dev/DISK
```

The stick contains the complete system, so this works without internet.

## After installing

1. Log in and change the password in Settings → System → Users.
2. Connect Tailscale: open Console and run `sudo tailscale up`.
3. In the Tailscale admin console, disable key expiry for this computer.
   Otherwise you lose remote access when the key expires.

## Update

Updates are not automatic, and that includes Chrome. Automatic updates are
prepared but turned off in `modules/updates.nix`. Until then, run this regularly.
It builds on your own computer and copies the result to `ompaos`, its Tailscale
name:

```sh
nix flake update
nixos-rebuild switch --flake .#ompaos --target-host root@ompaos
```

Commit `flake.lock` afterwards. If an update goes wrong, choose an older version
in the boot menu.
