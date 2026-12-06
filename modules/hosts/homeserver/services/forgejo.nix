{
  services.forgejo = {
    enable = true;
    settings = {
      server = {
        DOMAIN = "git.lan.leonhardt.dev";
        ROOT_URL = "https://git.lan.leonhardt.dev";
        HTTP_PORT = 3000;
      };
      service.DISABLE_REGISTRATION = true;
      log.ROOT_PATH = "/var/log/forgejo";
    };
  };
}
