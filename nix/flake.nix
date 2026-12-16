{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nix-darwin,
      nixpkgs,
      home-manager,
      rex,
      ...
    }:
    let
      darwinSystem = "aarch64-darwin";
      linuxSystem = "x86_64-linux";
      profiles = [
        "home"
        "work"
      ];
      darwinUsername =
        let
          sudoUser = builtins.getEnv "SUDO_USER";
          user = builtins.getEnv "USER";
        in
        if sudoUser != "" then sudoUser else user;
      username = "jcmcmaster";
      fullName = "Jim McMaster";
      email =
        let
          value = builtins.getEnv "EMAIL";
        in
        if value != "" then value else "jmcmaster008@gmail.com";
      bicepOverlay = _: previous: {
        bicep-lsp =
          let
            bundle = previous.fetchzip {
              url = "https://github.com/Azure/bicep/releases/download/v0.34.44/bicep-langserver.zip";
              hash = "sha256-BzApHse1rQoq//nASULKayFG0C2gaU+CrX9vOCncIb8=";
              stripRoot = false;
            };
          in
          previous.writeShellScriptBin "Bicep.LangServer" ''
            exec ${previous.dotnetCorePackages.runtime_8_0}/bin/dotnet \
              ${bundle}/Bicep.LangServer.dll "$@"
          '';
      };
      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ bicepOverlay ];
        };
      mkHome =
        profile:
        home-manager.lib.homeManagerConfiguration {
          pkgs = mkPkgs darwinSystem;
          extraSpecialArgs = {
            inherit email fullName;
            username = darwinUsername;
          };
          modules = [
            ./home-manager/common.nix
            ./home-manager/${profile}.nix
          ];
        };
      mkDarwin =
        profile:
        nix-darwin.lib.darwinSystem {
          system = darwinSystem;
          pkgs = mkPkgs darwinSystem;
          specialArgs.username = darwinUsername;
          modules = [
            ./nix-darwin/common.nix
            ./nix-darwin/${profile}.nix
          ];
        };
      mkNixos =
        profile:
        nixpkgs.lib.nixosSystem {
          system = linuxSystem;
          specialArgs = { inherit email fullName username; };
          modules = [
            ./hosts/nixos
            home-manager.nixosModules.home-manager
            {
              nixpkgs.overlays = [ bicepOverlay ];
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit email fullName username; };
                users.${username}.imports = [
                  rex.homeManagerModules.default
                  ./home-manager/common.nix
                  ./home-manager/linux.nix
                  ./home-manager/${profile}.nix
                ];
              };
            }
          ];
        };
    in
    {
      homeConfigurations = nixpkgs.lib.genAttrs profiles mkHome;
      darwinConfigurations = nixpkgs.lib.genAttrs profiles mkDarwin;
      nixosConfigurations.nixos = mkNixos "home";
    };
}
