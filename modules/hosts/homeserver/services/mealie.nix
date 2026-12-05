{ lib, ... }:

{
  services.mealie = {
    enable = true;
    settings = {
      BASE_URL = "mealie.lan.leonhardt.dev";
      TZ = "Europe/London";
    };
  };

  # No module options exist for setting the user mealie runs as.
  systemd.services.mealie.serviceConfig.DynamicUser = lib.mkForce false;

  users.users.mealie = {
    isSystemUser = true;
    group = "mealie";
  };
  users.groups.mealie = { };
}
