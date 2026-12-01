{ config, lib, pkgs, ... }:

let
  cfg = config.hm.mumble;
in {
  options.hm.mumble = {
    enable = lib.mkEnableOption "Enable Mumble and Virtual Mic configuration";

    sinkName = lib.mkOption {
      type = lib.types.str;
      default = "mic_virtual_sink";
      description = "Nome interno do sink nulo que recebe o áudio do Mumble.";
    };

    sourceName = lib.mkOption {
      type = lib.types.str;
      default = "mic_virtual";
      description = "Nome interno do microfone virtual exposto para outros apps.";
    };

    sourceDescription = lib.mkOption {
      type = lib.types.str;
      default = "Microfone do Celular (Mumble)";
      description = "Descrição exibida na lista de dispositivos de entrada de áudio.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Pacotes adicionais para instalar junto (ex: qpwgraph).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      mumble
      pavucontrol
    ] ++ cfg.extraPackages;

    xdg.configFile."pipewire/pipewire.conf.d/99-mic-virtual.conf".text = ''
      context.modules = [
        {
          name = "libpipewire-module-loopback"
          args = {
            node.description = "${cfg.sourceDescription}"
            capture.props = {
              node.name        = "${cfg.sinkName}"
              node.description = "Entrada Mumble (Sink Interno)"
              media.class      = "Audio/Sink"
              audio.rate       = 48000
              audio.channels   = 2
              audio.position   = [ FL FR ]
              object.invisible = false
              priority.session = 0
              node.passive     = true
            }
            playback.props = {
              node.name        = "${cfg.sourceName}"
              node.description = "${cfg.sourceDescription}"
              media.class      = "Audio/Source"
              audio.rate       = 48000
              audio.channels   = 2
              audio.position   = [ FL FR ]
              node.virtual     = true
              priority.session = 0
            }
          }
        }
      ]
    '';
  };
}
