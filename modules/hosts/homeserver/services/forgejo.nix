{ config, ... }:

let
  DOMAIN = "git.lan.leonhardt.dev";
in
{
  services.forgejo = {
    enable = true;
    settings = {
      server = {
        inherit DOMAIN;
        ROOT_URL = "https://${DOMAIN}";
        HTTP_PORT = 3000;
        START_SSH_SERVER = true;
        SSH_DOMAIN = DOMAIN;
        SSH_PORT = 2222;
        BUILTIN_SSH_SERVER_USER = "git";
        SSH_LISTEN_HOST = "0.0.0.0";
        SSH_LISTEN_PORT = 2222;
      };
      service.DISABLE_REGISTRATION = true;
      log.ROOT_PATH = "/var/log/forgejo";
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
    2222
  ];
}
