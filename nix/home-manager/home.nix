{ lib, pkgs, ... }:
{
  home.packages =
    with pkgs;
    [ ffmpeg ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      discord
      exercism
      musescore
      signal-desktop
      slack
    ];
}
