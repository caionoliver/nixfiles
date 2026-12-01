# home.nix
{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.hm.discord;
  pkgs-unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true; # Discord é unfree
  };
in {
  options.hm.discord.enable = lib.mkEnableOption "Discord (from nixpkgs-unstable, with Krisp working via FHS)";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs-unstable.discord ];
  };
}
