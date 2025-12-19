# /home/marek/configurations/nixos/modules/networking/firewall.nix

{ config, pkgs, ... }:

{
  # Enable the native KDE Connect program
  # This automatically opens ports 1714-1764 for you
  programs.kdeconnect.enable = true;

  networking.firewall = {
    enable = true;

    # Allow ICMP/Ping traffic (useful for network troubleshooting)
    allowPing = true;

    # Only add ports here if you have a specific reason (e.g., a local game server or SSH)
    allowedTCPPorts = [ ];
    allowedUDPPorts = [ ];

    # We removed port 123 and the manual ranges because they are now handled
    # automatically or by the system's stateful tracking.
  };
}
