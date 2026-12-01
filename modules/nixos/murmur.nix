{ config, lib, pkgs, ... }:

let
  cfg = config.nm.murmur;
in {
  options.nm.murmur = {
    enable = lib.mkEnableOption "Enable Murmur (Mumble server) system configuration";

    registerName = lib.mkOption {
      type = lib.types.str;
      default = "Servidor Local";
      description = "Nome do servidor exibido na lista de conexão do Mumble.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 64738;
      description = "Porta TCP/UDP usada pelo servidor Murmur.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Se true, libera a porta do Murmur no firewall (TCP e UDP).";
    };
  };

  config = lib.mkIf cfg.enable {
    services.murmur = {
      enable = true;
      hostName = "0.0.0.0";
      registerName = cfg.registerName;
      port = cfg.port;
      bandwidth = 130000;
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.port ];
      allowedUDPPorts = [ cfg.port ];
    };
  };
}
