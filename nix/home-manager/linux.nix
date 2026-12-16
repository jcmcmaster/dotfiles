{ pkgs, ... }:
{
  fonts.fontconfig.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };
  programs.rex.enable = true;
  services.rex.enable = true;

  home.packages = with pkgs; [
    github-copilot-cli
    nerd-fonts.jetbrains-mono
    obsidian
    omp
    spotify
    vscode
  ];
}
