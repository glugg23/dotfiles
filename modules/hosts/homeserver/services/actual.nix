{
  services.actual = {
    enable = true;
    user = "actual";
    group = "actual";
    settings.port = 5006;
  };

  users.users.actual = {
    isSystemUser = true;
    group = "actual";
  };
  users.groups.actual = { };
}
