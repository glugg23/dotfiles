{
  services.sanoid = {
    enable = true;
    templates = {
      daily = {
        frequently = 0;
        hourly = 24;
        daily = 7;
        weekly = 1;
        monthly = 1;
        yearly = 1;
        autoprune = true;
        autosnap = true;
      };
      backup = {
        frequently = 0;
        hourly = 0;
        daily = 7;
        weekly = 4;
        monthly = 12;
        yearly = 2;
        autoprune = true;
        autosnap = false;
      };
    };

    datasets = {
      "dpool/backup" = {
        recursive = true;
        processChildrenOnly = true;
        useTemplate = [ "backup" ];
      };

      "rpool/os/var/lib" = {
        recursive = true;
        processChildrenOnly = true;
        useTemplate = [ "daily" ];
      };

      "rpool/os/var/lib/jellyfin" = {
        skip_children = true;
      };
    };
  };
}
