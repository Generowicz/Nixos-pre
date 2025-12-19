# /home/marek/configurations/nixos/modules/hardware/udev.nix

{ config, pkgs, lib, ... }:

{
  services.udev.packages = with pkgs; [
    ledger-udev-rules
  ];
}
