# /home/marek/configurations/nixos/modules/hardware/bluetooth.nix

{ config, pkgs, lib, ... }:

{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; # Automatically turn on Bluetooth when the system starts
    settings = {
      General = {
        # Enable battery level reporting for your Shokz headset in the KDE tray
        Experimental = true;
        # FastConnectable improves reconnecting speed
        FastConnectable = true;
      };
    };
  };

  # Optional: Adds a tool to manage Bluetooth from the terminal if the GUI fails
  environment.systemPackages = with pkgs; [
    bluez
  ];
}
