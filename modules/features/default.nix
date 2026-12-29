{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    dig
    file
    pciutils
    pv
    tree
    usbutils
  ];
}
