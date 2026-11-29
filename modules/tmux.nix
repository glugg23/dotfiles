{
  programs.tmux = {
    enable = true;
    baseIndex = 1;
    historyLimit = 50000;
    newSession = true;
    shortcut = "a";
    terminal = "screen-256color";
    extraConfig = builtins.readFile ../config/tmux.conf;
  };
}
