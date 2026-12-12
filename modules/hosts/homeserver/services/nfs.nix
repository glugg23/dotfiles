{
  services.nfs.server.enable = true;

  networking.firewall.interfaces.tailscale0 =
    let
      ports = [
        111
        2049
      ];
    in
    {
      allowedTCPPorts = ports;
      allowedUDPPorts = ports;
    };
}
