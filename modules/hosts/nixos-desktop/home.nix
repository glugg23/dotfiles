{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

{
  imports = [
    ../../cursor.nix
    ../../firefox.nix
    ../../git/home.nix
    ../../kitty.nix
    ../../mpv.nix
    ../../neovim.nix
    ../../podman/home.nix
    ../../ssh.nix
    ../../zsh/home.nix
  ];

  home.username = "max";
  home.homeDirectory = "/home/max";

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  home.stateVersion = "26.11";
}
