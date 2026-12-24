{
  # Automatic updates. To turn them on, push this repository to GitHub and
  # remove the `# ` in front of the lines below. The repository must be public,
  # or the computer needs its own access token.
  #
  # system.autoUpgrade = {
  #   enable = true;
  #   flake = "github:Thomson2412/OmpaOS";
  #   # Use the newest 26.11 packages instead of the ones in flake.lock, so that
  #   # Chrome and security updates arrive without `nix flake update`.
  #   flags = [
  #     "--override-input"
  #     "nixpkgs"
  #     "github:NixOS/nixpkgs/nixos-26.11"
  #   ];
  #   dates = "12:00";
  #   randomizedDelaySec = "30min";
  #   persistent = true; # catch up if the computer was off
  #   # Install in the background; the update is used from the next restart.
  #   operation = "boot";
  #   allowReboot = false;
  # };
}
