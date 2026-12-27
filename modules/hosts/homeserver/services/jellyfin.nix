{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.jellyfin = {
    enable = true;
    group = "media";
    hardwareAcceleration = {
      enable = true;
      type = "qsv";
      device = "/dev/dri/renderD128";
    };
  };

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-compute-runtime
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  users.users.jellyfin.extraGroups = [
    "render"
    "video"
  ];

  systemd.services.jellyfin-attachments-dedupe =
    let
      jellyfinName = config.systemd.services.jellyfin.name;
      attachmentsDir = "${config.services.jellyfin.dataDir}/data/attachments";
    in
    {
      description = "Deduplicate Jellyfin attachments";
      conflicts = [ jellyfinName ];
      after = [ jellyfinName ];

      script = ''
        ${pkgs.jdupes}/bin/jdupes \
          --recurse \
          --one-file-system \
          --permissions \
          --order=time \
          --link-hard \
          "${attachmentsDir}"
      '';
      postStop = "${pkgs.systemd}/bin/systemctl --no-block start ${jellyfinName}";

      unitConfig.RequiresMountsFor = attachmentsDir;
      serviceConfig = {
        Type = "oneshot";
        TimeoutStartSec = "infinity";
      };
    };

  systemd.timers.jellyfin-attachments-dedupe = {
    description = "Periodically deduplicate Jellyfin attachments";

    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnCalendar = "Sun *-*-* 05:00:00";
      Persistent = true;
      RandomizedDelaySec = "30m";
    };
  };
}
