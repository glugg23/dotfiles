{
  boot.supportedFilesystems = [ "nfs" ];

  systemd.mounts = [
    {
      what = "100.65.81.83:/mnt/nfs/home/max";
      where = "/mnt/homeserver";
      type = "nfs";
      mountConfig.Options = "noatime";
    }
  ];

  systemd.automounts = [
    {
      where = "/mnt/homeserver";
      automountConfig.TimeoutIdleSec = "600";
      after = [
        "network-online.target"
        "tailscale-online.target"
      ];
      wants = [
        "network-online.target"
        "tailscale-online.target"
      ];
      wantedBy = [ "multi-user.target" ];
    }
  ];
}
