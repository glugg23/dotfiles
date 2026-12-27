{
  services.syncoid = {
    enable = true;
    commonArgs = [
      "--no-privilege-elevation"
      "--no-sync-snap"
    ];
    interval = "*-*-* 00:15:00";

    commands = {
      "rpool/os/var/lib" = {
        target = "dpool/backup";
        recursive = true;
        extraArgs = [
          "--skip-parent"
          "--exclude-snaps=^autosnap_.+_hourly$"
        ];
      };
    };
  };
}
