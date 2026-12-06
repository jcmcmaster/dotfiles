{
  config,
  lib,
  pkgs,
  name,
  username,
  email,
  ...
}:
let
  corporateCa = "$HOME/.corporate-ca.pem";
  combinedCaBundle = "$HOME/.combined-ca-bundle.pem";
  corporateCaVariables = {
    NIX_SSL_CERT_FILE = combinedCaBundle;
    SSL_CERT_FILE = combinedCaBundle;
    NODE_EXTRA_CA_CERTS = corporateCa;
    GIT_SSL_CAINFO = combinedCaBundle;
  };
in
{
  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    sessionVariables = {
      "EDITOR" = "nvim";
    };
    sessionPath = [
      "$HOME/.local/share/mise/shims"
      "$HOME/.local/bin"
    ];
    sessionVariablesExtra = ''
      # Fill in paths missing from sessions started without nix-darwin.
      for shell_path in ${lib.escapeShellArg config.home.profileDirectory}/bin /opt/homebrew/bin /opt/homebrew/sbin; do
        if [ -d "$shell_path" ]; then
          case ":$PATH:" in
            *":$shell_path:"*) ;;
            *) export PATH="$PATH:$shell_path" ;;
          esac
        fi
      done
      unset shell_path
    '';
    stateVersion = "23.11"; # Don't change this
    packages = with pkgs; [
      azure-cli # Azure CLI
      bash-language-server # Bash language server
      bat # better cat
      bicep-lsp # Bicep language server
      curl # CLI web client
      docker-language-server # Docker language server
      eslint # JavaScript linter
      fd # better find
      fsautocomplete # F# language server
      graphql-language-service-cli # GraphQL language server
      htop # system stats
      jq # JSON CLI tools
      lemminx # XML language server
      lua-language-server # Lua language server
      marksman # Markdown language server
      nixd # Nix language server
      nixfmt # Nix formatter
      powershell-editor-services # PowerShell language server
      pyright # Python language server
      ripgrep # fast grep
      roslyn-ls # C# language server
      terraform # Terraform CLI
      terraform-ls # Terraform language server
      taplo # TOML language server
      tmux # terminal multiplexer
      tree # directory visualizer
      tree-sitter # AST tools
      vim-language-server # Viml language server
      vscode-css-languageserver # CSS language server
      vscode-json-languageserver # JSON language server
      wget # CLI web client
      yaml-language-server # YAML language server
      yq # YAML CLI tools
    ];
  };

  # Use macOS's /bin/zsh with Home Manager's session environment.
  programs.zsh = {
    enable = true;
    package = null;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = false;
    envExtra = ''
      # Check again in child shells after the certificates have been installed.
      if [ -r "${corporateCa}" ] && [ -r "${combinedCaBundle}" ]; then
        ${lib.concatMapAttrsStringSep "\n  " (
          name: path: ''export ${name}="${path}"''
        ) corporateCaVariables}
      fi
    '';
  };

  # friendly interactive shell
  programs.fish = {
    enable = true;
    shellInit = ''
      if test -r "${corporateCa}"; and test -r "${combinedCaBundle}"
        ${lib.concatMapAttrsStringSep "\n  " (
          name: path: ''set -gx ${name} "${path}"''
        ) corporateCaVariables}
      end
    '';
    shellAliases = {
      cd = "z";
      diff = "nvim -d";
      g = "git";
      vi = "nvim";
      vim = "nvim";
    };
    interactiveShellInit = ''
      function fdg -a path depth
        set -q path[1]; or set path ~
        set -q depth[1]; or set depth 1
        set target (fd . $path -t d -d $depth | fzf)
        if set -q target[1]
          z $target
        end
      end

      function fp
        fdg ~/Projects 1
      end
    '';
    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
    ];
  };

  # fuzzy finder
  programs.fzf = {
    enable = true;
    enableZshIntegration = false;
  };

  # GitHub CLI
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  # Git and gitconfig
  programs.git = {
    enable = true;
    settings = {
      user.name = name;
      user.email = email;
      init.defaultBranch = "main";
      alias = {
        a = "add";
        aa = "add --all";
        acmp = "!f() { git add -A && git commit -m \"$*\" && git push; }; f";
        b = "branch";
        c = "checkout";
        cdd = "checkout -- .";
        cm = "commit --message";
        cmp = "!f() { git commit --message \"$*\" && git push; }; f";
        d = "diff";
        dc = "diff --cached";
        dd = "difftool --dir-diff";
        ddc = "difftool --dir-diff --cached";
        f = "fetch";
        l = "log";
        s = "status";
        sc = "switch -c";
      };
    };
  };

  # Nix Home Manager
  programs.home-manager.enable = true;

  # dependency manager
  programs.mise = {
    enable = true;
    enableZshIntegration = false;
  };

  # text editor
  programs.neovim = {
    enable = true;
    withRuby = false;
    withPython3 = false;
    sideloadInitLua = true;
  };

  # pretty prompt
  programs.starship = {
    enable = true;
    enableZshIntegration = false;
    presets = [
      "nerd-font-symbols"
    ];
  };

  # better cd
  programs.zoxide = {
    enable = true;
    enableZshIntegration = false;
  };
}
