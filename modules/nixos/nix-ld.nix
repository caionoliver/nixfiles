{ config, lib, pkgs, ... }:
let
  cfg = config.nm.nix-ld;
in
{
  options.nm.nix-ld = {
    enable = lib.mkEnableOption "Common Nix-ld libraries";
  };

  config = lib.mkIf cfg.enable {
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        glib
        zlib
        xz
        zstd
        bzip2
        libffi
        sqlite
        ncurses
        readline
        curl
        libbsd
        libxml2

        # System
        systemd
        util-linux
        libcap
        libusb1

        # File system
        e2fsprogs
        expat
        fuse

        # Audio
        alsa-lib
        libogg
        libpulseaudio
        libvorbis
        libsndfile
        openal
        pipewire

        # Graphics
        cairo
        fontconfig
        freetype
        libdrm
        libgbm
        libGL
        libglvnd
        libvdpau
        libva
        vulkan-loader

        # Images / media
        libpng
        libjpeg
        libwebp
        libtiff
        gdk-pixbuf
        ffmpeg

        # GTK / UI
        atk
        at-spi2-atk
        at-spi2-core
        cups
        dbus
        gtk2
        gtk3
        gtk4
        harfbuzz
        icu
        nspr
        nss
        pango

        # Qt
        libinput
        libevdev
        mtdev
        double-conversion
        pcre2
        md4c
        libb2

        # X11 / Wayland
        libxcb
        libxkbcommon
        libxmu
        wayland
        libxcb-cursor
        libx11
        libxext
        libxrender
        libxi
        libxrandr
        libxcursor
        libxfixes
        libxcomposite
        libxdamage
        libxtst
        libsm
        libice
        libxcb-image
        libxcb-keysyms
        libxcb-render-util
        libxcb-wm

        # Misc
        krb5
        lm_sensors
        openssl
        pciutils

        # Crypto
        libxcrypt
        libxcrypt-legacy

        # SDL2
        SDL2
        SDL2_image
        SDL2_mixer
        SDL2_ttf

        # SDL1
        SDL
        SDL_image
        SDL_mixer
        SDL_ttf
      ];
    };
  };
}
