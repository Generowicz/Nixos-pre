{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./modules/desktop/kde-plasma.nix
      ./modules/system/power.nix
      ./modules/system/garbage-collect.nix
      ./modules/networking/firewall.nix
      ./modules/hardware/udev.nix
      ./modules/system/pipewire.nix
      ./modules/system/bluetooth.nix
      ./modules/system/clamav.nix
    ];

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # --- GLOBAL BROWSER POLICIES ---
  # This forces extensions into Brave and Vivaldi simultaneously
  programs.chromium = {
    enable = true;
    extensions = [
      "nkbihfbeogaeaoehlefnkodbefgpgknn" # MetaMask
      "acmacodlbocakomhpldnhiandclebmge" # Rabby Wallet
    ];
  };
  # -------------------------------

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Keeps only the last 10 versions
  boot.loader.systemd-boot.configurationLimit = 10;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Networking
  networking.networkmanager.enable = true;

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.flatpak.enable = true;

  # Define a user account.
  users.users.marek = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    # Note: Most apps are now managed in home-manager/home.nix
    packages = with pkgs; [
      tree # Handy for visualizing folder structures
    ];
  };

  # --- FONT CONFIGURATION ---
  # This enables the icons for Kitty and eza (ls)
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
  # ---------------------------

  system.stateVersion = "25.11";
  services.displayManager.defaultSession = lib.mkForce "plasma";
}
