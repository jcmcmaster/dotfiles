{ config, pkgs, ... }:
let
  dotfilesPath = "${config.home.homeDirectory}/Projects/dotfiles";
  linkTo = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/${path}";
  ghostty = pkgs.ghostty;
in
{
  fonts.fontconfig.enable = true;

  xdg.dataFile."applications/com.mitchellh.ghostty.desktop".text = builtins.replaceStrings
    [ "DBusActivatable=true" ]
    [ "DBusActivatable=false" ]
    (builtins.readFile "${ghostty}/share/applications/com.mitchellh.ghostty.desktop");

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
