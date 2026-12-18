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

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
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

      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          overlays = [
            unstableOverlay
            nix-vscode-extensions.overlays.default
          ];
          config.allowUnfree = true;
        };

      mkHost =
        {
          hostName,
          system ? "x86_64-linux",
          username ? "jtdubs",
          extraModules ? [ ],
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
              ];
              nixpkgs.config.allowUnfree = true;
            }
            disko.nixosModules.disko
            ./hosts/${hostName}
          ] ++ extraModules;
        };

      mkHome =
        {
          hostName,
          system ? "x86_64-linux",
          username ? "jtdubs",
          extraHomeModules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = mkPkgs system;
          extraSpecialArgs = {
            inherit
              inputs
              theme
              hostName
              username
              ;
          };
          modules = [
            ./modules/home/core.nix
            ./modules/home/desktop.nix
            ./modules/home/apps.nix
          ] ++ extraHomeModules;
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
        pebble = mkHost { hostName = "pebble"; };
        boulder = mkHost { hostName = "boulder"; };
      };

      homeConfigurations = {
        "jtdubs@pebble" = mkHome {
          hostName = "pebble";
          extraHomeModules = [ ./hosts/pebble/home.nix ];
        };
        "jtdubs@boulder" = mkHome {
          hostName = "boulder";
          extraHomeModules = [ ./hosts/boulder/home.nix ];
        };
      };
    };
}
