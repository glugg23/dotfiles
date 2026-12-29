{
  disko.devices = {
    disk = {
      nvme0 = {
        device = "/dev/disk/by-id/nvme-CT1000P310SSD8_25345250E64E";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            esp = {
              type = "EF00";
              size = "1G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            swap = {
              size = "16G";
              content = {
                type = "swap";
                discardPolicy = "both";
                randomEncryption = true;
              };
            };
            rpool = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "rpool";
              };
            };
          };
        };
      };
      sda = {
        device = "/dev/disk/by-id/ata-ST4000NT001-3M2101_WX12HDSK";
        type = "disk";
        content = {
          type = "gpt";
          partitions.dpool = {
            size = "100%";
            content = {
              type = "zfs";
              pool = "dpool";
            };
          };
        };
      };
      sdb = {
        device = "/dev/disk/by-id/ata-ST4000NT001-3M2101_WX12HH74";
        type = "disk";
        content = {
          type = "gpt";
          partitions.dpool = {
            size = "100%";
            content = {
              type = "zfs";
              pool = "dpool";
            };
          };
        };
      };
    };
    zpool = {
      rpool = {
        type = "zpool";
        # TODO: Update this to mirror once second nvme drive installed
        # mode = "mirror";
        options = {
          ashift = "12";
          autotrim = "on";
        };
        rootFsOptions = {
          acltype = "posixacl";
          atime = "off";
          canmount = "off";
          compression = "lz4";
          dnodesize = "auto";
          mountpoint = "none";
          xattr = "sa";
        };
        datasets =
          let
            mkDataSet = m: {
              type = "zfs_fs";
              options.mountpoint = "legacy";
              mountpoint = m;
            };
            mntNone = {
              type = "zfs_fs";
              options.mountpoint = "none";
            };
          in
          {
            "os" = mkDataSet "/";
            "os/home" = mkDataSet "/home";
            "os/nix" = mkDataSet "/nix";
            "os/var" = mkDataSet "/var";
            "os/var/lib" = mkDataSet "/var/lib";
            "os/var/lib/actual" = mkDataSet "/var/lib/actual";
            "os/var/lib/forgejo" = mkDataSet "/var/lib/forgejo";
            "os/var/lib/jellyfin" = mkDataSet "/var/lib/jellyfin";
            "os/var/lib/jellyfin/data" = mntNone;
            "os/var/lib/jellyfin/data/attachments" = mkDataSet "/var/lib/jellyfin/data/attachments";
            "os/var/lib/jellyfin/data/subtitles" = mkDataSet "/var/lib/jellyfin/data/subtitles";
            "os/var/lib/jellyfin/metadata" = mkDataSet "/var/lib/jellyfin/metadata";
            "os/var/lib/mealie" = mkDataSet "/var/lib/mealie";
            "os/var/lib/qbittorrent" = mkDataSet "/var/lib/qBittorrent";
            "os/var/lib/sonarr" = mkDataSet "/var/lib/sonarr";
          };
      };
      dpool = {
        type = "zpool";
        # TODO: Change this to raidz when adding 2 more drives
        mode = "mirror";
        options.ashift = "12";
        rootFsOptions = {
          acltype = "posixacl";
          atime = "off";
          canmount = "on";
          compression = "lz4";
          dnodesize = "auto";
          mountpoint = "/mnt";
          xattr = "sa";
        };
        datasets =
          let
            dataSet = {
              type = "zfs_fs";
            };
          in
          {
            "backup" = dataSet;
            "backup/actual" = dataSet;
            "backup/forgejo" = dataSet;
            "backup/jellyfin" = dataSet;
            "backup/mealie" = dataSet;
            "backup/qbittorrent" = dataSet;
            "backup/sonarr" = dataSet;
            "media" = dataSet // {
              options.recordsize = "1M";
            };
            "nfs" = dataSet;
            "nfs/home" = dataSet;
            "nfs/home/max" = dataSet // {
              options.sharenfs = "rw=100.95.41.39:100.67.121.32,sync,no_subtree_check";
            };
          };
      };
    };
  };
}
