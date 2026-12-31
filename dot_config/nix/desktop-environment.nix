{ config, pkgs, ... }:

{
  imports = [
    "/home/nestor/.config/nix/utils/dolphin-overlay.nix"
    # "/home/nestor/.config/nix/utils/nnn.nix"
  ];
  programs.firefox.enable = true;
  programs.thunderbird.enable = true;
  programs.kdeconnect.enable = true;

  services.power-profiles-daemon.enable = true;
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.fira-code
    font-awesome_4
  ];
  fonts.fontDir.enable = true;

  programs.niri.enable = true;

  xdg.portal={
    enable = true; 
    extraPortals = [
      pkgs.xdg-desktop-portal-termfilechooser
    ];
  };
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.swaylock = {};

  services.mopidy = {
    enable = true;
    extensionPackages = with pkgs; [
      mopidy-local
      mopidy-tidal
      mopidy-iris
      # mopidy-mpd
    ];
    settings ={
      core={
        restore_state = true;
      };
      audio = {
        mixer = "none";
        mixer_volume=100;
        output = "pipewiresink";
      };

      local = {
        enabled = true;
        media_dir = "$HOME/media/Mopidy";
        data_dir =  "$HOME/media/Mopidy/data";
        scan_timeout = 1000;
      };

      logging = {
        color = true;
        console_format = "%(levelname)-8s %(message)s";
        debug_format = "%(levelname)-8s %(asctime)s [%(process)d:%(threadName)s] %(name)s\n";
        debug_file = "mopidy.log";
        verbosity = 4;
      };

      mpd = {
        enabled = false;
        # hostname = "127.0.0.1";
      };
      
      tidal = {
        enabled = true;
        quality = "LOSSLESS";
        auth_method = "OAUTH";
        login_server_port = 8989;
        lazy = false;
        login_method = "AUTO";
      };
    };
	};
  environment.systemPackages = with pkgs;
  [
    wf-recorder
    qt6Packages.qt6ct
    libsForQt5.qt5ct
    kdePackages.breeze
    kdePackages.breeze-gtk
    #######
    # EDC #
    #######
    helix
    foot
    zathura
    mpv
    imv
    (pkgs.nnn.override { withNerdIcons= true; })
    xdg-desktop-portal-termfilechooser
    fuzzel
    keepassxc
    aerc
    luakit

    ############
    # DE TOOLS #
    ############
    wl-clipboard
    wlsunset
    dunst
    awww
    swaylock
    swayidle
    waybar
    waybar-mpris
    xwayland-satellite
    power-profiles-daemon
    brightnessctl
    ddcutil
    graphviz
    rlwrap
    gst_all_1.gstreamer
    rtorrent
    bemoji # too useful to not be in here 
    wob
    fzf #(not so used yet)
    wev
    fastfetch
    libnotify
    mpd
    mpd-mpris
    anki
    syncthing
    keepassxc
    calcurse # calendar thing
    bluetui
    crosspipe
    discordo
    chezmoi
    signal-cli

    kdePackages.dolphin
    kdePackages.qtsvg 
    kdePackages.kio # needed since 25.11
    kdePackages.kio-fuse #to mount remote filesystems via FUSE
    kdePackages.kio-extras #extra protocols support (sftp, fish and more)
    qt5.qtbase
    qt5.qtwayland
    libxcb
    xcbutil
    xcbutilkeysyms
    xcbutilwm
    xcbutilimage
    xcbutilrenderutil
  ];
  qt5.enable = true;
  environment.variables = {
    QT_QPA_PLATFORM_PLUGIN_PATH="${pkgs.qt5.qtbase.bin}/lib/qt-${pkgs.qt5.qtbase.version}/plugins"; 
    QT_QPA_PLATFORM="xcb";
};
}
