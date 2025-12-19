{ config, lib, pkgs, ... }:

{
  config = {
    # Optimise the store by hard-linking identical files to save space
    nix.settings.auto-optimise-store = true;

    # Automated Garbage Collection
    nix.gc = {
      automatic = true;
      dates = "weekly";
      # Deletes generations older than 30 days
      options = "--delete-older-than 30d";
    };

    # Boot Menu Safety:
    # Only keep the 10 most recent generations in the systemd-boot menu.
    boot.loader.systemd-boot.configurationLimit = 10;
  };
}
