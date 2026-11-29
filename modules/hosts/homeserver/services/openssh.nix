{
  services.openssh = {
    enable = true;
    settings = {
      AllowUsers = [ "max" ];
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
