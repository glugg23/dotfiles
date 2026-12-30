{ pkgs, ... }:

{
  programs.niri.enable = true;
  environment.systemPackages = with pkgs; [
    xwayland-satellite
  ];

  xdg.portal.config =
    let
      config = {
        "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
      };
    in
    {
      niri = config;
      common = config;
    };

  systemd.user.services.plasma-xdg-desktop-portal-kde = {
    overrideStrategy = "asDropin";
    environment.QT_QPA_PLATFORMTHEME = "kde";
  };
}
