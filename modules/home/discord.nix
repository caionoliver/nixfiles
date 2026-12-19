# home.nix
{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.hm.discord;

  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in {
  options.hm.discord.enable = lib.mkEnableOption "Discord install and manage settings";

  config = lib.mkIf cfg.enable {
    programs.discord = {
      enable = true;
      package = unstable.discord;
      settings = {
        DANGEROUS_ENABLE_DEVTOOLS_ONLY_ENABLE_IF_YOU_KNOW_WHAT_YOURE_DOING = true;
        SKIP_HOST_UPDATE = true;
      };
    };
  };
}
