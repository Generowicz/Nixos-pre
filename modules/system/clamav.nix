{ config, pkgs, lib, ... }:

{
  services.clamav = {
    daemon.enable = true;
    daemon.settings = {
      User = lib.mkForce "root";
      LocalSocketGroup = "root";
      LocalSocketMode = "660";

      # Use syslog instead of a file to avoid "directory not found" issues
      # This sends logs to 'journalctl -u clamav-daemon'
      LogSyslog = true;
      LogTime = true;

      HeuristicScanPrecedence = true;
      StructuredDataDetection = true;

      # Real-time Settings (Updated for 1.4.x)
      OnAccessMaxFileSize = "50M";
      OnAccessIncludePath = [ "/home/marek/Downloads" ];
      OnAccessPrevention = true;
      OnAccessExcludeUname = lib.mkForce "root";
    };

    clamonacc.enable = true;

    updater = {
      enable = true;
      interval = "hourly";
    };
  };

  # Ensure the run directory exists for the socket
  systemd.tmpfiles.rules = [
    "d /run/clamav 0755 root root -"
  ];

  security.apparmor.enable = true;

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
