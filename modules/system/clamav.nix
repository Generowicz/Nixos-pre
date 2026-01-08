{ config, pkgs, lib, ... }:

{
  services.clamav = {
    daemon.enable = true;
    daemon.settings = {
      LocalSocket = "/run/clamav/clamd.ctl";
      LocalSocketGroup = "root";
      LocalSocketMode = "660";
      LogSyslog = true;
      LogTime = true;

      # On-Access Settings
      OnAccessMaxFileSize = "50M";
      OnAccessIncludePath = [ "/home/marek/Downloads" ];
      OnAccessPrevention = true;
      OnAccessExcludeUname = lib.mkForce "root";

      # FIXED: Using /run/wrappers/bin/sudo so the setuid bit works
      VirusEvent = "/run/wrappers/bin/sudo -u marek ${pkgs.libnotify}/bin/notify-send -u critical 'Virus Detected' 'ClamAV found %v and blocked access.'";
    };
    clamonacc.enable = true;
    updater.enable = true;
  };

  # Dedicated config for clamonacc to avoid status=2 parser errors
  environment.etc."clamav/clamonacc.conf".text = ''
    LocalSocket /run/clamav/clamd.ctl
    OnAccessIncludePath /home/marek/Downloads
    OnAccessPrevention yes
    OnAccessExtraScanning yes
    OnAccessExcludeUname root
  '';

  # DAEMON OVERRIDE: Give the clamav user 'Superpowers'
  systemd.services.clamav-daemon.serviceConfig = {
    ProtectHome = lib.mkForce false;
    ProtectSystem = lib.mkForce false;
    PrivateTmp = lib.mkForce false;
    # Required for the daemon to scan files in /home and handle fanotify verdicts
    CapabilityBoundingSet = [ "CAP_SYS_ADMIN" "CAP_DAC_OVERRIDE" "CAP_FOWNER" ];
    AmbientCapabilities = [ "CAP_SYS_ADMIN" "CAP_DAC_OVERRIDE" "CAP_FOWNER" ];
  };

  # SCANNER OVERRIDE: Kernel-level interception
  systemd.services.clamav-clamonacc = {
    description = lib.mkForce "ClamAV On-Access Scanner";
    after = [ "clamav-daemon.service" ];
    requires = [ "clamav-daemon.service" ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      ExecStart = lib.mkForce "${pkgs.clamav}/bin/clamonacc -F --config-file=/etc/clamav/clamonacc.conf --fdpass";
      Restart = "always";
      RestartSec = "15s";
      ProtectHome = false;
      # Scanner MUST run as root to register with fanotify
      User = "root";
      CapabilityBoundingSet = [ "CAP_SYS_ADMIN" "CAP_DAC_OVERRIDE" "CAP_FOWNER" "CAP_IPC_LOCK" ];
      AmbientCapabilities = [ "CAP_SYS_ADMIN" "CAP_DAC_OVERRIDE" "CAP_FOWNER" "CAP_IPC_LOCK" ];
    };
  };

  # Allow the clamav user to run notify-send via sudo without a password
  security.sudo.extraRules = [{
    users = [ "clamav" ];
    commands = [{
      command = "${pkgs.libnotify}/bin/notify-send";
      options = [ "NOPASSWD" ];
    }];
  }];

  # Manual daily scan timer
  systemd.services.clamav-daily-scan = {
    description = "Trigger ClamAV scan on /home";
    script = "${pkgs.clamav}/bin/clamdscan --multiscan --no-summary --quiet /home/marek";
    serviceConfig = { Type = "oneshot"; };
  };

  systemd.timers.clamav-daily-scan = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "03:00";
      Persistent = true;
    };
  };

  environment.systemPackages = [ pkgs.libnotify pkgs.clamav ];
}
