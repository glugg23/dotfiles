{ config, pkgs, ... }:

{
  services.qbittorrent = {
    enable = true;
    webuiPort = 8081;
    serverConfig = {
      Preferences = {
        WebUI = {
          Username = "max";
        };
      };
      LegalNotice.Accepted = true;
    };
  };

  systemd.services.qbittorrent.serviceConfig.ExecStartPre =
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

  sops.secrets.qbittorrent = {
    owner = "qbittorrent";
  };

  users.users.qbittorrent.uid = 988;
}
