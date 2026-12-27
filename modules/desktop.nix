{ lib, pkgs, ... }:
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Language, keyboard and account are already configured here.
  services.gnome.gnome-initial-setup.enable = false;

  environment.gnome.excludePackages = with pkgs; [
    epiphany
    gnome-connections
    gnome-font-viewer
    gnome-logs
    gnome-music
    gnome-system-monitor
    gnome-tour
    yelp
  ];

  environment.systemPackages = with pkgs; [
    bitwarden-desktop
    gnomeExtensions.dash-to-dock
    google-chrome

    # Spell checking in GNOME apps
    hunspellDicts.nl_NL
    hunspellDicts.de_DE
    hunspellDicts.en_GB-ise
    hunspellDicts.en_US
  ];

  # Policies; these also apply to Google Chrome.
  programs.chromium = {
    enable = true;
    extensions = [
      "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
    ];
    extraOpts = {
      # Leave passwords to Bitwarden.
      PasswordManagerEnabled = false;
      DefaultBrowserSettingEnabled = false;
      SpellcheckEnabled = true;
      SpellcheckLanguage = [
        "nl"
        "de"
        "en-GB"
        "en-US"
      ];
    };
  };

  xdg.mime.defaultApplications = lib.genAttrs [
    "text/html"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
  ] (_: "google-chrome.desktop");

  # Defaults only: they can still be changed in GNOME itself.
  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/shell".favorite-apps = [
          "google-chrome.desktop"
          "onlyoffice-desktopeditors.desktop"
          "foto-import.desktop"
          "bitwarden.desktop"
          "org.gnome.Nautilus.desktop"
        ];
        "org/gnome/shell".enabled-extensions = [ pkgs.gnomeExtensions.dash-to-dock.extensionUuid ];
        "org/gnome/shell/extensions/dash-to-dock" = {
          dock-fixed = true;
          extend-height = true;
          show-apps-at-top = true;
          custom-theme-shrink = true;
          dash-max-icon-size = lib.gvariant.mkInt32 36;
          disable-overview-on-startup = true;
        };
        "org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";
      };
    }
  ];

  # Sound
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Printing
  services.printing.enable = true;
  services.printing.drivers = [ pkgs.cnijfilter2 ];
  services.avahi.nssmdns4 = true;
  services.ipp-usb.enable = true;
  hardware.printers = {
    ensureDefaultPrinter = "Canon";
    ensurePrinters = [
      {
        name = "Canon";
        description = "Canon TS5350i";
        deviceUri = "socket://cEEE38400000.local:9100";
        model = "canonts5350i.ppd";
        ppdOptions.PageSize = "A4";
      }
    ];
  };
}
