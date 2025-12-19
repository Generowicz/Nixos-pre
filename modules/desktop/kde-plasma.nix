# modules/desktop/kde-plasma.nix

{ config, pkgs, ... }:

{
  # Desktop (Plasma 6 + Wayland)

  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;
}

