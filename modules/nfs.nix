{
  boot.supportedFilesystems = [ "nfs" ];

  systemd.mounts = [
    {
      what = "100.65.81.83:/mnt/nfs/home/max";
      where = "/mnt/homeserver";
      type = "nfs";
      mountConfig.Options = "noatime";
      after = [ "tailscale-online.target" ];
      wants = [ "tailscale-online.target" ];
    }
  ];

  systemd.automounts = [
    {
      where = "/mnt/homeserver";
      automountConfig.TimeoutIdleSec = "600";
      wantedBy = [ "multi-user.target" ];
    }
  ];
}
