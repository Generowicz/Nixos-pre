{ config, lib, pkgs, ... }:

# This module does not define its own options, it simply enforces a specific configuration.
# For a more advanced module, you would turn these hardcoded values into configurable options.

{
  # 1. Configuration Implementation
  config = {
    # Set the garbage collection parameters as specified by the user's input.
    nix.gc = {
      # Enable automatic garbage collection
      automatic = true;

      # Set the frequency for the systemd timer
      # This corresponds to the 'OnCalendar' setting for the nix-gc.timer unit.
      dates = "weekly";

      # Set the options passed to the 'nix-store --gc' command.
      # This cleans up older generations and limits the number of symlinks deleted.
      options = "--delete-older-than 30d --max-delete-links 5";
    };
  };
}
