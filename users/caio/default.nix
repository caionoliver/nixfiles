# Home Manager configuration file.
# Check https://github.com/nix-community/home-manager/ for more information.

{ config, inputs, lib, pkgs, userName, homeDir, ... }:

{
  imports = [
    ./git.nix
  ];

  # NOTE: Loading all homeManagerModules
  # All modules have been loaded before, you could disable them explicitly
  # hm.allModules.enable = true; # (default)

  # NOTE: Setup home configuration.
  home = {
    username = userName;
    homeDirectory = homeDir;
  };

  # NOTE: .local/bin in $PATH
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.bash.enable = true;

  nixpkgs.config.permittedInsecurePackages = [
    "electron-39.8.10"
  ];

  home.packages = with pkgs; [
    # media and socials
    spotify
    telegram-desktop
    gimp
    mpv

    # productivity
    libreoffice-qt
    pdfstudioviewer
    masterpdfeditor
    obsidian
    syncthing

    # security
    bitwarden-desktop
    ente-auth
    proton-vpn

    # utils
    cabextract
    fzf
    killall
    htop
    pulseaudio
    python3
    qbittorrent
    ripgrep
    which
    gnutar
    unrar
    unzip
    p7zip

  ];

  fonts.fontconfig.enable = true;
  xdg.enable = true;

  programs.home-manager.enable = true;

  home.stateVersion = "26.05"; # NOT CHANGE THIS UNTIL READ RELEASE NOTES.

  systemd.user.startServices = "sd-switch"; # Nice reload on switch.
}
