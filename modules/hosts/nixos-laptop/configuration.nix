{
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./file-systems.nix
    ./hardware-configuration.nix
    ../../features
    ../../fonts.nix
    ../../git
    ../../kde.nix
    ../../lid-guard.nix
    ../../limine.nix
    ../../mullvad.nix
    ../../nfs.nix
    ../../nh.nix
    ../../niri/nixos.nix
    ../../nix.nix
    ../../noctalia/nixos.nix
    ../../pipewire.nix
    ../../plymouth.nix
    ../../podman/nixos.nix
    ../../tailscale.nix
    ../../zsh
  ];

  nixpkgs.overlays = [
    (import ../../overlays/dolphin.nix)
  ];

  hardware.bluetooth.enable = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.tmp.useTmpfs = true;
  boot.zswap.enable = true;
  swapDevices = [ { device = "/.swap/swapfile"; } ];

  networking.hostName = "nixos-laptop";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  console.keyMap = "uk";

  services.displayManager.defaultSession = lib.mkForce "niri";
  services.libinput.enable = true;
  services.flatpak.enable = true;
  services.upower.enable = true;

  services.fprintd.lid-guard = {
    enable = true;
    lidPath = "LID0";
    extraPamServices = [ "login" ];
  };

  services.avahi = {
    enable = true;
    settings.publish = {
      publish-addresses = true;
      publish-workstation = true;
    };
  };

  programs.steam.enable = true;
  programs.direnv.enable = true;

  environment.systemPackages = with pkgs; [
    btop
    fastfetch
    gimp
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.ffmpegthumbs
    kdePackages.gwenview
    kdePackages.kde-cli-tools
    libreoffice-qt-stable
    obsidian
    pavucontrol
    qbittorrent
    spotify
    vesktop
    vscodium-fhs
    yazi
  ];

  systemd.sleep.settings.Sleep.HibernateDelaySec = "1h";
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandlePowerKey = "suspend-then-hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };

  environment.sessionVariables = {
    XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
    ];
  };

  users.users.max = {
    isNormalUser = true;
    extraGroups = [
      "max"
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.zsh;
    initialHashedPassword = "$y$j9T$gOnjuoA8TAbuXxDP.DQuV/$Rs/32JtuGKtdVy2J8QZsHqzcErS2sFs/zf8IBMVuNRC";
  };

  virtualisation.vmVariantWithBootLoader.virtualisation = {
    cores = 4;
    memorySize = 8192;
  };

  system.stateVersion = "25.11";
}
