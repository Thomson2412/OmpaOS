# Settings specific to this one computer.
{
  imports = [
    ../../modules/base.nix
    ../../modules/desktop.nix
    ../../modules/disk.nix
    ../../modules/office.nix
    ../../modules/photos.nix
    ../../modules/remote-access.nix
    ../../modules/updates.nix
    ../../modules/users.nix
  ];

  networking.hostName = "ompaos";

  # Release this machine was first installed with. Do not change on upgrades.
  system.stateVersion = "26.11";
}
