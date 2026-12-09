{ config, pkgs, ... }:

{
  services.caddy = {
    enable = true;
    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/caddy-dns/digitalocean@v0.0.0-20250606074528-04bde2867106" ];
      hash = "sha256-c6WJL6CuvcYAN3a6Sro8QWS6X7vcsMe2nFVPvub9qf0";
    };
    globalConfig = ''
      acme_dns digitalocean {env.DIGITALOCEAN_API_TOKEN}
    '';
    virtualHosts = {
      "actual.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :5006
      '';
      "git.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :3000
      '';
      "jellyfin.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :8096
      '';
      "mealie.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :9000
      '';
      "pihole.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :8001
      '';
      "qbittorrent.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :8081
      '';
      "sonarr.lan.leonhardt.dev".extraConfig = ''
        reverse_proxy :8989
      '';
    };
  };

  sops.secrets."caddy/env" = {
    owner = "caddy";
    restartUnits = [ config.systemd.services.caddy.name ];
  };

  systemd.services.caddy.serviceConfig.EnvironmentFile = [ config.sops.secrets."caddy/env".path ];
}
