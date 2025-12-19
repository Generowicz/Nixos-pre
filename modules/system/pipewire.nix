# /home/marek/configurations/nixos/modules/hardware/pipewire.nix

{ config, pkgs, lib, ... }:

{
  # Enable RealtimeKit for audio priority (prevents crackling under load)
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you ever want to do professional audio work, enable jack:
    jack.enable = true;

    # Optional: Enable Bluetooth high-quality codecs
    wireplumber.extraConfig = {
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.roles" = [ "a2dp_sink" "a2dp_source" "headset_head" "headset_audio_gateway" ];
      };
    };
  };

  # Helpful audio tools for the user
  environment.systemPackages = with pkgs; [
    pulsemixer # CLI mixer (run 'pulsemixer' in terminal)
    pavucontrol # GUI mixer (better than the standard KDE one)
  ];
}
