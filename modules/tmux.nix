{
  programs.tmux = {
    enable = true;
    baseIndex = 1;
    historyLimit = 50000;
    keyMode = "vi";
    newSession = true;
    secureSocket = false; # required on server
    shortcut = "a";
    terminal = "screen-256color";
    extraConfig = builtins.readFile ../config/tmux.conf;
  };
}
