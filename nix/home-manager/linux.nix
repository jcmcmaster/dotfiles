{
  config,
  lib,
  pkgs,
  ...
}:
let
  dotfilesPath = "${config.home.homeDirectory}/Projects/dotfiles";
  linkTo = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/${path}";
  ghostty = pkgs.ghostty;
in
{
  fonts.fontconfig.enable = true;

  # Keep the signed-in GNOME session from requesting suspend or blanking and
  # locking after inactivity on the always-on NixOS server.
  dconf.settings = {
    "org/gnome/desktop/session" = {
      idle-delay = lib.hm.gvariant.mkUint32 0;
    };
    "org/gnome/desktop/screensaver" = {
      idle-activation-enabled = false;
      lock-enabled = false;
    };
    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
      sleep-inactive-battery-type = "nothing";
    };
  };

  xdg.dataFile."applications/com.mitchellh.ghostty.desktop".source =
    pkgs.runCommand "com.mitchellh.ghostty.desktop" { }
      ''
        substitute ${ghostty}/share/applications/com.mitchellh.ghostty.desktop "$out" \
          --replace-fail 'DBusActivatable=true' 'DBusActivatable=false'
      '';

  xdg.configFile = {
    "ghostty/config.ghostty".source = linkTo "ghostty/config";
    "nvim".source = linkTo "nvim";
  };
  home.file.".omp/agent/config.yml".source = linkTo "omp/config.yml";

  home.packages = with pkgs; [
    ghostty
    github-copilot-cli
    nerd-fonts.jetbrains-mono
    obsidian
    omp
    spotify
    vscode
  ];
}
