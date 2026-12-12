{ config, lib, ... }:

{
  services = {
    pihole-ftl = {
      enable = true;
      openFirewallDHCP = true;
      openFirewallDNS = true;
      queryLogDeleter.enable = true;
      lists = [
        {
          url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
          description = "StevenBlack unified hosts";
        }
        {
          url = "https://v.firebog.net/hosts/Easylist.txt";
          description = "EasyList";
        }
        {
          url = "https://v.firebog.net/hosts/Easyprivacy.txt";
          description = "EasyPrivacy";
        }
        {
          url = "https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext";
          description = "Peter Lowe’s Ad and tracking server list";
        }
        {
          url = "https://malware-filter.gitlab.io/malware-filter/urlhaus-filter-agh-online.txt";
          description = "Online Malicious URL Blocklist";
        }
        {
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
          description = "Multi PRO https://github.com/hagezi/dns-blocklists";
        }
      ];
      settings = {
        dns = {
          listeningMode = "ALL";
          upstreams = [
            "1.1.1.1"
            "1.0.0.1"
          ];
          revServers = [
            "true,100.64.0.0/10,100.100.100.100"
          ];
        };
        dhcp = {
          active = true;
          start = "192.168.0.4";
          end = "192.168.0.254";
          router = "192.168.0.1";
          leaseTime = "24h";
        };
      };
    };

    pihole-web = {
      enable = true;
      hostName = "pihole.lan.leonhardt.dev";
      ports = [ 8001 ];
    };
  };

  sops.secrets."pihole/env" = {
    owner = "pihole";
    restartUnits = [ config.systemd.services.pihole-ftl.name ];
  };

  systemd.services.pihole-ftl = {
    after = [ "tailscale-online.target" ];
    wants = [ "tailscale-online.target" ];
    serviceConfig.EnvironmentFile = [ config.sops.secrets."pihole/env".path ];
  };

  services.resolved.settings.Resolve = {
    DNSStubListener = false;
    DNS = [ "192.168.0.3" ];
  };
  environment.etc."resolv.conf".source = lib.mkIf config.services.resolved.enable (
    lib.mkForce "/run/systemd/resolve/resolv.conf"
  );
}
