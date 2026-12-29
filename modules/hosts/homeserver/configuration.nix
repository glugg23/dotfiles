{
  config,
  pkgs,
  secrets,
  ...
}:

{
  imports = [
    ./disko.nix
    ./hardware-configuration.nix
    ./services
    ../../features
    ../../git
    ../../nh.nix
    ../../nix.nix
    ../../tailscale.nix
    ../../tmux.nix
    ../../zsh
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # TODO: Check if we need to use a specific ZFS kernel version
  # https://wiki.nixos.org/wiki/ZFS#Selecting_the_latest_ZFS-compatible_Kernel
  boot.supportedFilesystems = [ "zfs" ];
  boot.zfs = {
    forceImportRoot = false;
    extraPools = [ "dpool" ];
  };
  boot.tmp.useTmpfs = true;

  networking.hostName = "homeserver";
  networking.hostId = "8425e349";

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  console.keyMap = "uk";

  services.fwupd.enable = true;
  services.zfs.autoScrub.enable = true;

  environment.systemPackages = with pkgs; [
    btop
  ];

  security.wrappers.btop = {
    source = "${pkgs.btop}/bin/btop";
    capabilities = "cap_perfmon+ep";
    owner = "root";
    group = "root";
  };

  users.users.max = {
    isNormalUser = true;
    extraGroups = [
      "max"
      "media"
      "wheel"
    ];
    shell = pkgs.zsh;
    initialHashedPassword = "$y$j9T$gOnjuoA8TAbuXxDP.DQuV/$Rs/32JtuGKtdVy2J8QZsHqzcErS2sFs/zf8IBMVuNRC";
  };
  users.groups.media = { };

  sops = {
    defaultSopsFile = "${builtins.toString secrets}/${config.networking.hostName}/secrets.yaml";
    age = {
      keyFile = "/var/lib/sops/age/keys.txt";
      generateKey = false;
      sshKeyPaths = [ ];
    };
    gnupg.sshKeyPaths = [ ];
  };

  nixpkgs.config.allowUnfree = false;

  system.stateVersion = "26.11";
}
