{ config, pkgs, ... }:

{
  services.clamav = {
    # 1. Background Scanner (clamd)
    daemon.enable = true;
    daemon.settings = {
      LogFile = "/var/log/clamav/clamd.log";
      LogTime = true;
      HeuristicScanPrecedence = true;
      StructuredDataDetection = true;

      # Real-time On-Access Settings
      OnAccessMaxFileSize = "50M";
      OnAccessIncludePath = [ "/home/marek/Downloads" ];
      OnAccessPrevention = true;
      ScanOnOpen = true;
      ScanOnWrite = true;
    };

    # 2. Enable the Real-time Protection Client
    clamonacc.enable = true; # Simply enable it; Nix handles the flags

    # 3. Database Updater (freshclam)
    updater = {
      enable = true;
      interval = "hourly";
    };
  };

  # 4. AppArmor Hardening
  security.apparmor.enable = true;

  # 5. Daily Automated Scan (3 AM)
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

  environment.systemPackages = [ pkgs.clamav ];
}
