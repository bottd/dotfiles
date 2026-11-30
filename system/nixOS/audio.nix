{ config, ... }:
{
  security.rtkit.enable = true;

  environment.systemPackages = [ config.services.pipewire.package.jack ];

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    extraConfig.pipewire-pulse."10-game-audio-sink" = {
      "pulse.cmd" = [
        {
          cmd = "load-module";
          args = "module-null-sink sink_name=game_audio_sink sink_properties=device.description=Game_Audio_Recording";
        }
      ];
    };
  };
}
