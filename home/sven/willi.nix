{pkgs, ...}: {
  imports = [
    ../common/global
    ../common/standard-desktop.nix

    # ../common/features/desktop/hyprland
    ../common/features/desktop/common/networkmanager.nix
    # ./features/desktop/common/wayland-wm/wofi.nix
    # ./features/desktop/wireless
    ../common/features/productivity
    ../common/features/productivity/mail.nix
    ../common/features/media
    ../common/features/media/dj.nix
    # ./features/pass
    ../common/features/games
    # TODO: For standard
    ../common/features/desktop/umbriel
    ../common/features/desktop/common/nextcloud-client.nix
    # ./features/desktop/common/kubernetes.nix
    # ./features/desktop/common/wayland-wm/qutebrowser.nix
    ../common/features/desktop/common/browser.nix
    # ../common/features/desktop/common/virtualisation.nix
    # ../common/features/desktop/common/linphone.nix
    ../common/features/desktop/extended.nix
    ../common/features/development
    # ./features/development/syncthing.nix

    ./ssh/ssh-config.nix

    ../common/features/work
  ];

  svenihoney.devel = {
    all = true;
    emacs = true;
    # helix = true;
    # code = true;
    zed = true;
  };
  # wallpaper = outputs.wallpapers.aenami-lunar;
  # colorscheme = inputs.nix-colors.colorSchemes.atelier-heath;
  # programs.emacs.package = pkgs.emacs30-pgtk;
  # services.emacs.package = pkgs.emacs30-pgtk;
  # services.blueman-applet.enable = true;

  monitors = [
    {
      name = "desc:BOE 0x06B4";
      width = 1920;
      height = 1080;
      workspace = "1";
      primary = true;
      scale = 1.0;
    }
    {
      name = "desc:Philips Consumer Electronics Company PHL 258B6QU UHB1625057564";
      width = 2560;
      height = 1440;
      x = 1920;
      workspace = "3";
      transform = 1;
    }
  ];
  # programs.caelestia.settings = {
  #   bar.excludedScreens = [
  #     "DP-2"
  #     "DP-3"
  #     "DP-4"
  #   ];
  # };
  home.packages = with pkgs; [
    gparted
    unison
  ];

  services.hyprsunset.enable = false;
  # home.packages = [pkgs.lenopow];
  # Qt does not read the fractional scalea correctly...
  # home.sessionVariables = {
  #   QT_SCREEN_SCALE_FACTORS = "1.33;1";
  # };
}
