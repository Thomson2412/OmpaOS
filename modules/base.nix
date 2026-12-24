{
  # Boot (UEFI only)
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
    editor = false;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Boot splash instead of text. Press Esc during startup to see the messages.
  boot.plymouth.enable = true;
  boot.kernelParams = [ "quiet" ];
  boot.consoleLogLevel = 3;

  # Drivers and firmware for practically any PC, so that no generated
  # hardware-configuration.nix is needed.
  hardware.enableAllHardware = true;
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.cpu.amd.updateMicrocode = true;
  services.fwupd.enable = true;

  zramSwap.enable = true;

  # Region
  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "nl_NL.UTF-8";
  i18n.extraLocales = [ "en_US.UTF-8/UTF-8" ];
  services.xserver.xkb = {
    layout = "us";
    variant = "altgr-intl"; # plain US, with accents on the right Alt key
  };
  console.useXkbConfig = true;

  # Nix
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nixpkgs.config.allowUnfree = true;
}
