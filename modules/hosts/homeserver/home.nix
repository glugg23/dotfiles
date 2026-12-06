{
  imports = [
    ../../git/home.nix
    ../../neovim.nix
    ../../ssh.nix
    ../../vim.nix
    ../../zsh/home.nix
  ];

  home.username = "max";
  home.homeDirectory = "/home/max";

  home.stateVersion = "26.11";
}
