{ config, lib, pkgs, ... }:
let
  cfg = config.nm.system;
in
{
  options.nm.system = {
    enable = lib.mkEnableOption "General system-wide environment options";

    audio = {
      enable = lib.mkEnableOption "audio support" // { default = true; };
      server = lib.mkOption {
        type = lib.types.enum [ "pipewire" "pulseaudio" ];
        default = "pipewire";
        description = "Audio server to use.";
      };
      alsa = {
        enable = lib.mkEnableOption "the PipeWire ALSA compatibility layer
        (ignored when audio.server is 'pulseaudio')"
        // { default = true; };
        support32Bit = lib.mkEnableOption "32-bit ALSA/audio support (Wine, Steam)";
      };
    };

    bluetooth = {
      enable = lib.mkEnableOption "Bluetooth via BlueZ.";
      powerOnBoot = lib.mkEnableOption "powering on the Bluetooth adapter at boot";
    };

    gpu = {
      acceleration.enable = lib.mkEnableOption "hardware GPU acceleration";
      support32Bit = lib.mkEnableOption "32-bit graphics libraries (Steam, Wine, older games)";
      drivers = lib.mkOption {
        type = lib.types.listOf (lib.types.enum [ "amd" "intel" "nvidia" ]);
        default = [ ];
        example = [ "intel" "nvidia" ];
        description = "GPU vendors present on this machine. An empty list means generic Mesa only. Requires gpu.acceleration.enable = true.";
      };
      extraPackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        example = lib.literalExpression "[ pkgs.intel-media-sdk ]";
        description = "Extra 64-bit driver/acceleration packages, added to hardware.graphics.extraPackages.
        E.g. intel-media-sdk for QSV on Intel GPUs older than Tiger Lake.";
      };
      extraPackages32 = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        example = lib.literalExpression "[ pkgs.driversi686Linux.intel-media-driver ]";
        description = "Extra 32-bit packages. Only used when gpu.support32Bit = true.";
      };
      nvidia.driver = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum [ "proprietary" "open" "only-oss" ]);
        default = null;
        description = ''
          Driver used when "nvidia" is in gpu.drivers.
          "proprietary": NVIDIA's closed driver (requires allowUnfree).
          "open": NVIDIA's open kernel modules with closed userspace
          (requires allowUnfree; Turing or newer GPUs only).
          "only-oss": nouveau, fully open source.
        '';
      };
    };

    network = {
      enable = lib.mkEnableOption "the network stack via NetworkManager" // { default = true; };
      firewall = {
        allowTCPPorts = lib.mkOption {
          type = lib.types.listOf lib.types.port;
          default = [ ];
          description = "TCP ports opened in the firewall.";
        };
        allowUDPPorts = lib.mkOption {
          type = lib.types.listOf lib.types.port;
          default = [ ];
          description = "UDP ports opened in the firewall.";
        };
      };
    };

    power = {
      enable = lib.mkEnableOption "power management via TLP";
      chargeThreshold = {
        start = lib.mkOption {
          type = lib.types.ints.between 0 100;
          default = 40;
          description = "Battery level (%) below which charging resumes.";
        };
        stop = lib.mkOption {
          type = lib.types.ints.between 0 100;
          default = 80;
          description = "Battery level (%) at which charging stops.";
        };
      };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [

    (lib.mkIf cfg.audio.enable {
      security.rtkit.enable = true;
    })

    (lib.mkIf (cfg.audio.enable && cfg.audio.server == "pipewire") {
      services.pipewire = {
        enable = true;
        alsa = {
          enable = cfg.audio.alsa.enable;
          support32Bit = lib.mkIf cfg.audio.alsa.support32Bit true;
        };
        pulse.enable = true;
      };
    })

    (lib.mkIf (cfg.audio.enable && cfg.audio.server == "pulseaudio") {
      services.pulseaudio = {
        enable = true;
        support32Bit = lib.mkIf cfg.audio.alsa.support32Bit true;
      };
      services.pipewire.enable = false;
    })

    (lib.mkIf cfg.bluetooth.enable {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = cfg.bluetooth.powerOnBoot;
        settings.General.Enable = "Source,Sink,Media,Socket";
      };
    })

    (let
      gpu = cfg.gpu;
      has = d: lib.elem d gpu.drivers;
    in
    lib.mkMerge [

      {
        assertions = [
          {
            assertion =
              gpu.acceleration.enable
              || (gpu.drivers == [ ]
                  && gpu.extraPackages == [ ]
                  && gpu.extraPackages32 == [ ]
                  && !gpu.support32Bit);
            message = "The nm.system.gpu options require nm.system.gpu.acceleration.enable = true.";
          }
          {
            assertion = !(has "nvidia") || gpu.nvidia.driver != null;
            message = "Set nm.system.gpu.nvidia.driver (proprietary, open or only-oss) when using 'nvidia' in gpu.drivers.";
          }
        ];
      }

      (lib.mkIf gpu.acceleration.enable (lib.mkMerge [
        {
          hardware.graphics = {
            enable = true;
            enable32Bit = lib.mkIf gpu.support32Bit true;
            extraPackages = gpu.extraPackages;
            extraPackages32 = lib.optionals gpu.support32Bit gpu.extraPackages32;
          };
        }

        (lib.mkIf (has "intel") {
          hardware.graphics = {
            extraPackages = [ pkgs.intel-media-driver ];
            extraPackages32 =
              lib.optionals gpu.support32Bit [ pkgs.driversi686Linux.intel-media-driver ];
          };
          environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
        })

        (lib.mkIf (has "nvidia" && lib.elem gpu.nvidia.driver [ "proprietary" "open" ]) {
          services.xserver.videoDrivers = [ "nvidia" ];
          hardware.nvidia = {
            modesetting.enable = true;
            open = gpu.nvidia.driver == "open";
          };
        })
        (lib.mkIf (has "nvidia" && gpu.nvidia.driver == "only-oss") {
          boot.initrd.kernelModules = [ "nouveau" ];
        })
      ]))
    ])

    (lib.mkIf cfg.network.enable {
      networking.networkmanager.enable = true;

      networking.firewall = {
        enable = true;
        allowedTCPPorts = cfg.network.firewall.allowTCPPorts;
        allowedUDPPorts = cfg.network.firewall.allowUDPPorts;
      };
    })

    (lib.mkIf cfg.power.enable {
      assertions = [
        {
          assertion = cfg.power.chargeThreshold.start < cfg.power.chargeThreshold.stop;
          message = "nm.system.power.chargeThreshold.start must be lower than stop.";
        }
      ];

      powerManagement.enable = true;
      services = {
        power-profiles-daemon.enable = lib.mkForce false;
        tlp = {
          enable = true;
          pd.enable = true;
          settings = {
            CPU_SCALING_GOVERNOR_ON_AC  = "performance";
            CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

            CPU_ENERGY_PERF_POLICY_ON_AC  = "performance";
            CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

            CPU_MIN_PERF_ON_AC  = 0;
            CPU_MAX_PERF_ON_AC  = 100;
            CPU_MIN_PERF_ON_BAT = 0;
            CPU_MAX_PERF_ON_BAT = 60;

            DISK_APM_LEVEL_ON_AC  = "254 254";
            DISK_APM_LEVEL_ON_BAT = "128 128";

            USB_AUTOSUSPEND = 1;

            START_CHARGE_THRESH_BAT0 = cfg.power.chargeThreshold.start;
            STOP_CHARGE_THRESH_BAT0  = cfg.power.chargeThreshold.stop;
            START_CHARGE_THRESH_BAT1 = cfg.power.chargeThreshold.start;
            STOP_CHARGE_THRESH_BAT1  = cfg.power.chargeThreshold.stop;
          };
        };
      };
      # Single interface for logind — don't mix with the top-level
      # lidSwitch/lidSwitchExternalPower/lidSwitchDocked shortcuts
      services.logind.settings.Login = {
        HandleLidSwitch              = "suspend";
        HandleLidSwitchExternalPower = "suspend";
        HandleLidSwitchDocked        = "ignore";
        HandlePowerKey               = "suspend";
        IdleAction                   = "ignore";
      };
    })

  ]);
}
