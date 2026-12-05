{
  services.syncoid = {
    enable = true;
    commonArgs = [
      "--no-privilege-elevation"
      "--no-sync-snap"
    ];
    interval = "daily";
    localSourceAllow = [
      "bookmark"
      "hold"
      "mount"
      "send"
    ];
    localTargetAllow = [
      "change-key"
      "compression"
      "create"
      "destroy"
      "mount"
      "mountpoint"
      "receive"
      "rollback"
    ];

    commands = {
      "rpool/os/var/lib" = {
        target = "dpool/backup";
        recursive = true;
        extraArgs = [
          "--delete-target-snapshots"
          "--skip-parent"
        ];
      };
    };
  };
}
