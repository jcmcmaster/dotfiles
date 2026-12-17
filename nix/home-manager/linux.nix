{ config, pkgs, ... }:
let
  dotfilesPath = "${config.home.homeDirectory}/Projects/dotfiles";
  linkTo = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/${path}";
  ghostty = pkgs.ghostty;
in
{
  fonts.fontconfig.enable = true;

  xdg.dataFile."applications/com.mitchellh.ghostty.desktop".source =
    pkgs.runCommand "com.mitchellh.ghostty.desktop" { } ''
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
