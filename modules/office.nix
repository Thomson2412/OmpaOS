{ lib, pkgs, ... }:
{
  programs.onlyoffice.enable = true;

  fonts.packages = with pkgs; [
    corefonts
    vista-fonts
    liberation-sans-narrow
    noto-fonts
    open-sans
  ];

  xdg.mime.defaultApplications =
    lib.genAttrs [
      "application/msword"
      "application/rtf"
      "application/vnd.oasis.opendocument.text"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/vnd.ms-excel"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.ms-powerpoint"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    ] (_: "onlyoffice-desktopeditors.desktop")
    // {
      # ONLYOFFICE also claims these; keep the simple apps.
      "application/pdf" = "org.gnome.Papers.desktop";
      "text/plain" = "org.gnome.TextEditor.desktop";
    };
}
