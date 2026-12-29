{
  pkgs,
  ...
}:
{
  programs = {
    skim = {
      enable = true;

      # defaultCommand = "fd --type f --hidden --exclude .git";
      # defaultOptions = [
      #   "--height 40%"
      #   "--border"
      #   "--layout=reverse"
      # ];
      # changeDirWidget = {
      #   command = "fd --type d"; # alt+c
      #   options = [ "--preview 'tree -C {} | head -200'" ];
      # };
      # fileWidget = {
      #   command = "fd --type f";
      #   options = [ "--preview 'head {}'" ];
      # };
      # historyWidget.command = "";

      enableZshIntegration = true;

      # tmux.enableShellIntegration = true;
      # tmux.shellIntegrationOptions = [ "-d 40%" ];
    };
  };
}
