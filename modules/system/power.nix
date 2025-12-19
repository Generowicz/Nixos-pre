# modules/system/power.nix

{ config, pkgs, lib, ... }:

{
  # ──────────────────────────
  # 🔋 ADVANCED POWER MANAGEMENT (TLP)
  # ──────────────────────────
  services.tlp.enable = true;

  # CRITICAL: Conflicting with TLP.
  services.power-profiles-daemon.enable = false;

  services.tlp.settings = {
    # Modern CPU Scaling
    CPU_SCALING_GOVERNOR_ON_AC = "performance";
    CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

    # Energy Performance Preference
    CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
    CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

    # Disk Power Management
    SATA_LINKPWR_ON_BAT = "min_power";

    # USB Stability Fix
    USB_AUTOSUSPEND = 1;
    USB_DENYLIST = "3511:2f06";
  };

  # ──────────────────────────
  # 💡 SYSTEMD LOGIND SETTINGS
  # ──────────────────────────
  services.logind.settings = {
    Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
      HandlePowerKey = "suspend";
    };
  };
}
