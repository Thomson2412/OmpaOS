# "Foto's importeren": our own small app, so that updates don't change how it
# works. See foto-import.py.
{ lib, pkgs, ... }:
let
  foto-import = pkgs.writers.writePython3Bin "foto-import" {
    # Line length and line breaks
    flakeIgnore = [
      "E501"
      "W503"
    ];
    makeWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath [
        pkgs.xdg-user-dirs
        pkgs.xdg-utils
        pkgs.zenity
      ])
    ];
  } (builtins.readFile ./foto-import.py);

  launcher = pkgs.makeDesktopItem {
    name = "foto-import";
    desktopName = "Foto's importeren";
    comment = "Foto's van een geheugenkaart op de computer zetten";
    exec = "foto-import";
    icon = "${./foto-import.svg}";
    categories = [ "Graphics" ];
  };
in
{
  environment.systemPackages = [
    foto-import
    launcher
  ];
}
