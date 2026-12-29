{
  config,
  lib,
  pkgs,
  ...
}:

let
  qbitUser = config.users.users.qbittorrent;
  qbitUid = toString qbitUser.uid;
  mullvadIpv4 = "141.98.252.67";
  mullvadPort = "51820";
  mark = 42;
in
{
  systemd.network = {
    enable = true;
    netdevs."50-wg0" = {
      netdevConfig = {
        Kind = "wireguard";
        Name = "wg0";
      };

      wireguardConfig = {
        PrivateKeyFile = config.sops.secrets.mullvad.path;
        FirewallMark = mark;
      };

      wireguardPeers = [
        {
          PublicKey = "IJJe0TQtuQOyemL4IZn6oHEsMKSPqOuLfD5HoAWEPTY=";
          AllowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          Endpoint = "${mullvadIpv4}:${mullvadPort}";
          RouteTable = 1000;
        }
      ];
    };

    networks."50-wg0" = {
      matchConfig.Name = "wg0";
      address = [
        "10.76.39.111/32"
        "fc00:bbbb:bbbb:bb01::d:276e/128"
      ];

      routingPolicyRules = [
        {
          To = "${mullvadIpv4}/32";
          Priority = 5;
        }

        {
          Table = "main";
          User = qbitUser.name;
          SuppressPrefixLength = 0;
          Priority = 30000;
          Family = "both";
        }

        {
          Table = 1000;
          User = qbitUser.name;
          Priority = 30001;
          Family = "both";
        }
      ];
    };
  };

  networking = {
    useNetworkd = true;
    useDHCP = true;
    firewall.checkReversePath = "loose";

    nftables = {
      enable = true;
      tables."${qbitUser.name}-vpn-guard" = {
        family = "inet";
        content = ''
          chain output {
            type filter hook output priority filter; policy accept;
            meta skuid ${qbitUid} oifname "lo" accept
            meta skuid ${qbitUid} oifname "wg0" accept
            meta mark 0x${lib.toHexString mark} ip daddr ${mullvadIpv4} udp dport ${mullvadPort} accept
            meta skuid ${qbitUid} counter drop
          }
        '';
      };
    };
  };

  sops.secrets.mullvad = {
    owner = "systemd-network";
  };

  environment.systemPackages = with pkgs; [
    wireguard-tools
  ];
}
