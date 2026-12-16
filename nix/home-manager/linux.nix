{ pkgs, ... }:
{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    github-copilot-cli
    nerd-fonts.jetbrains-mono
    obsidian
    omp
    spotify
    vscode
  ];
}
