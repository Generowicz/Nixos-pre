{ config, pkgs, ... }:

{
  services.clamav = {
    # 1. Background Scanner (clamd)
    daemon.enable = true;
    daemon.settings = {
      # Log to a specific file for easier monitoring
      LogFile = "/var/log/clamav/clamd.log";
      LogTime = true;

      # Heuristic Analysis (Catch suspicious patterns, not just exact signatures)
      HeuristicScanPrecedence = true;
      StructuredDataDetection = true;

      # Real-time On-Access Settings
      # Note: 'fanotify' requires clamd to run as root to block access
      OnAccessMaxFileSize = "50M";
      OnAccessIncludePath = [ "/home/marek/Downloads" ];
      OnAccessPrevention = true;
      ScanOnOpen = true;
      ScanOnWrite = true;
    };

    # 2. Enable the Real-time Protection Client
    clamonacc = {
      enable = true;
      extraArgs = [ "--fdpass" ]; # Required for clamonacc to talk to the daemon
    };

    # 3. Database Updater (freshclam)
    updater = {
      enable = true;
      interval = "hourly"; # Check for new definitions every hour
    };
  };

  # 4. AppArmor Hardening
  # This confines the ClamAV process so that even if the scanner itself
  # is exploited (CVE-2025-20128), it cannot reach the rest of your system.
  security.apparmor = {
    enable = true;
  };

  # 5. Daily Automated Scan (3 AM)
  # Uses the daemon (clamdscan) for high speed and low CPU impact
  systemd.services.clamav-daily-scan = {
    description = "Trigger ClamAV scan on /home";
    script = "${pkgs.clamav}/bin/clamdscan --multiscan --no-summary --quiet /home/marek";
    serviceConfig = {
      Type = "oneshot";
    };
  };

  systemd.timers.clamav-daily-scan = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "03:00";
      Persistent = true;
    };
  };

  # Keep the CLI tool available for manual scans
  environment.systemPackages = [ pkgs.clamav ];
}
