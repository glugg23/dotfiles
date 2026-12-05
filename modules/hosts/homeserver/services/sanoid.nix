{
  services.sanoid = {
    enable = true;
    templates = {
      daily = {
        hourly = 0;
        daily = 7;
        weekly = 4;
        monthly = 12;
        yearly = 1;
        autoprune = true;
        autosnap = true;
      };
    };

    datasets = {
      "rpool/os/var/lib" = {
        recursive = true;
        processChildrenOnly = true;
        useTemplate = [ "daily" ];
      };
    };
  };
}
