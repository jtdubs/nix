{
  description = "jtdubs multi-host NixOS & Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    leaf = {
      url = "github:jtdubs/leaf";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    fullstack = {
      url = "github:jtdubs/fullstack";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      disko,
      nix-vscode-extensions,
      ...
    }@inputs:
    let
      theme = import ./theme/lib.nix;

      unstableOverlay = final: _prev: {
        unstable = import nixpkgs-unstable {
          system = final.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      };

      mkHost =
        {
          hostName,
          system ? "x86_64-linux",
          username ? "jtdubs",
          extraModules ? [ ],
          extraHomeModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              inputs
              theme
              hostName
              username
              ;
          };
          modules = [
            {
              nixpkgs.overlays = [
                unstableOverlay
                nix-vscode-extensions.overlays.default
              ];
              nixpkgs.config.allowUnfree = true;
            }
            disko.nixosModules.disko
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                extraSpecialArgs = {
                  inherit
                    inputs
                    theme
                    hostName
                    username
                    ;
                };
                users.${username} = {
                  imports = [
                    ./modules/home/core.nix
                    ./modules/home/desktop.nix
                    ./modules/home/apps.nix
                  ] ++ extraHomeModules;
                };
              };
            }
            ./hosts/${hostName}
          ] ++ extraModules;
        };
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            }
          )
        );
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "nix-config";
          packages = with pkgs; [
            deadnix
            jq
            nh
            nil
            nixfmt
            statix
          ];
        };
      });

      nixosConfigurations = {
        pebble = mkHost {
          hostName = "pebble";
          extraHomeModules = [ ./hosts/pebble/home.nix ];
        };
        boulder = mkHost {
          hostName = "boulder";
          extraHomeModules = [ ./hosts/boulder/home.nix ];
        };
      };
    };
}
