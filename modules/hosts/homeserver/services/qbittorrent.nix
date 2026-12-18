{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.qbittorrent = {
    enable = true;
    group = "media";
    webuiPort = 8081;
    serverConfig = {
      BitTorrent = {
        ExcludedFileNamesEnabled = true;
        Session = {
          BTProtocol = "TCP";
          DefaultSavePath = "/mnt/media/qbittorrent";
          DisableAutoTMMByDefault = false;
          DisableAutoTMMTriggers.CategorySavePathChanged = false;
          DisableAutoTMMTriggers.DefaultSavePathChanged = false;
          ExcludedFileNames = "*.rar, *.r[0-9]*";
          GlobalDLSpeedLimit = 20000;
          GlobalUPSpeedLimit = 2000;
          Interface = "wg0";
          InterfaceName = "wg0";
          Preallocation = true;
          QueueingSystemEnabled = false;
          WebTorrentSTUNServer = "0.0.0.0"; # https://github.com/arvidn/libtorrent/issues/9301
        };
      };
      Core.AutoDeleteAddedTorrentFile = "IfAdded";
      LegalNotice.Accepted = true;
      Preferences.WebUI = {
        AlternativeUIEnabled = true;
        RootFolder = "${pkgs.vuetorrent}/share/vuetorrent";
        Username = "max";
      };
    };
  };

  systemd.services.qbittorrent.serviceConfig = {
    UMask = "002";
    TimeoutStopSec = lib.mkForce 90; # default is 30 mins...
    ExecStartPre =
      let
        confFile = "${config.services.qbittorrent.profileDir}/qBittorrent/config/qBittorrent.conf";
        pwdFile = config.sops.secrets.qbittorrent.path;
        script = pkgs.writeShellScript "qbittorrent-pre-start" ''
          HASH=$(cat "${pwdFile}")
          if grep -q '^WebUI\\Password_PBKDF2=' "${confFile}"; then
            ${pkgs.gnused}/bin/sed -i "s|^WebUI\\\\Password_PBKDF2=.*|WebUI\\\\Password_PBKDF2=\"$HASH\"|" "${confFile}"
          else
            ${pkgs.gnused}/bin/sed -i "/^\[Preferences\]/a WebUI\\\\Password_PBKDF2=\"$HASH\"" "${confFile}"
          fi
        '';
      in
      pkgs.lib.mkAfter [ "${script}" ];
  };

  sops.secrets.qbittorrent = {
    owner = "qbittorrent";
  };

  users.users.qbittorrent.uid = 988;
}
