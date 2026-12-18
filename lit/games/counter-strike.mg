``attr:
title "Counter-Strike"
kind "tool"
layer "home/linux"
``

# Counter-Strike

The game's ``autoexec.cfg``, written straight into the [Steam](steam.mg)
library. It starts from ``unbindall``, so every binding the game has is one
listed here.

``nix:file="home/linux/games/counter-strike.nix":
{ config, ... }:
{
  home.file."${config.xdg.dataHome}/Steam/steamapps/common/Counter-Strike Global Offensive/game/csgo/cfg/autoexec.cfg".text =
    ''
      unbindall

      // Mouse Look
      m_yaw "0.022"
      m_pitch "0.022"
      cl_mouselook "1"
      bind "MOUSE_X" "yaw"
      bind "MOUSE_Y" "pitch"
      bind "MOUSE1" "+attack"
      bind "MOUSE2" "+attack2"
      bind "MOUSE3" "player_ping"    // Middle click = ping
      bind "MOUSE5" "+lookatweapon"  // Front side button = inspect

      // Movement
      bind "w" "+forward"
      bind "a" "+left"
      bind "s" "+back"
      bind "d" "+right"
      bind "SPACE" "+jump"
      bind "MWHEELDOWN" "+jump"
      bind "CTRL" "+duck"
      bind "SHIFT" "+sprint"

      // Weapon Actions
      bind "r" "+reload"
      bind "q" "drop"
      bind "e" "+use"

      // Weapon Slots
      bind "1" "slot1"
      bind "2" "slot2"
      bind "3" "slot3"
      bind "4" "slot4"
      bind "5" "slot5"

      // Comms
      bind "b" "buymenu"
      bind "TAB" "+showscores"
      bind "v" "+voicerecord"
      bind "y" "messagemode"      // All chat
      bind "u" "messagemode2"     // Team chat
      bind "ENTER" "messagemode"  // All chat
      bind "`" "toggleconsole"
      bind "ESCAPE" "cancelselect"

      // Grenades
      bind "z" "slot10"  // Molotov/Incendiary
      bind "x" "slot9"   // Decoy
      bind "c" "slot8"   // Smoke
      bind "g" "slot6"   // HE Grenade
      bind "f" "slot7"   // Flashbang

      cl_radar_square_always "1"
      sensitivity "0.75"

      // Sound - mute all except MVP and bomb
      snd_deathcamera_volume "0"
      snd_menumusic_volume "0"
      snd_mvp_volume "0.35"
      snd_roundaction_volume "0"
      snd_roundend_volume "0"
      snd_roundstart_volume "0"
      snd_bombvolume "0.35"
      snd_tensecondwarning_volume "0"
    '';
}
``
