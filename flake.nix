{
  description = "frostvim nixvim configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
    };
    kanoxo = {
      url = "github:FKouhai/kanoxo-colorscheme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
    };
  };

  outputs =
    {
      nixpkgs,
      nixvim,
      flake-parts,
      pre-commit-hooks,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;

      # Auto-discover all subdirectories under a path and return an attrset of
      # { name = import <path/name>; } — dropping any non-directory entries.
      # This means adding a new plugin folder automatically exposes it as a
      # nixvimModule without touching this file.
      autoModules =
        dir:
        builtins.mapAttrs (name: _: import (dir + "/${name}")) (
          lib.filterAttrs (_: t: t == "directory") (builtins.readDir dir)
        );
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-linux"
        "x86_64-linux"
        "aarch64-darwin"
      ];

      flake = {
        nixvimModules =
          # Full frostvim configuration — backward compatible, this is what consumers import
          {
            default = import ./config;
            # Keymaps, vimopts, and package config without any plugins — useful for
            # consumers who want to cherry-pick individual plugin modules.
            base =
              { pkgs, ... }:
              {
                imports = [
                  ./config/keymaps.nix
                  ./config/vimopts.nix
                ];
                config = {
                  package = pkgs.neovim-unwrapped;
                  luaLoader.enable = false;
                };
              };
          }
          # Individual plugin and colorscheme modules, auto-discovered from the filesystem.
          # Adding a new directory under config/plugins or config/colorschemes is enough.
          // autoModules ./config/plugins
          // autoModules ./config/colorschemes;
      };

      perSystem =
        {
          system,
          self',
          lib,
          ...
        }:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ inputs.kanoxo.overlays.default ];
          };

          nixvimLib = nixvim.lib.${system};
          nixvim' = nixvim.legacyPackages.${system};
          nixvimModule = {
            inherit pkgs;
            module = {
              imports = [ (import ./config) ];
              package = lib.mkForce inputs.neovim-nightly-overlay.packages.${system}.default;
            };
            extraSpecialArgs = {
              inherit inputs;
            };
          };
          nvim = nixvim'.makeNixvimWithModule nixvimModule;

          # Full frostvim config with the local kanoxo, for theme iteration
          # with all plugins. kanagawa is off so it can't fight kanoxo.
          mkKanoxoPreview =
            variant: transparent:
            nixvim'.makeNixvimWithModule {
              inherit pkgs;
              module = {
                imports = [ nixvimModule.module ];
                colorschemes.kanagawa.enable = false;
                kanoxo = {
                  enable = true;
                  inherit variant transparent;
                };
              };
              extraSpecialArgs = { inherit inputs; };
            };

          # Wrap a preview build as a `bin/nvim` launcher script.
          mkPreviewBin =
            name: variant: transparent:
            pkgs.writeShellScriptBin name ''
              exec ${mkKanoxoPreview variant transparent}/bin/nvim "$@"
            '';
        in
        {
          checks = {
            default = nixvimLib.check.mkTestDerivationFromNixvimModule nixvimModule;
            pre-commit-check = pre-commit-hooks.lib.${system}.run {
              src = ./.;
              hooks = {
                statix.enable = true;
                nixfmt.enable = true;
              };
            };
          };

          formatter = pkgs.nixfmt;

          packages = {
            default = nvim;
          };

          devShells = {
            default = pkgs.mkShell {
              inherit (self'.checks.pre-commit-check) shellHook;
              packages = [
                (mkPreviewBin "kanoxo-preview-wave" "wave" false)
                (mkPreviewBin "kanoxo-preview-wave-transparent" "wave" true)
                (mkPreviewBin "kanoxo-preview-dragon" "dragon" false)
                (mkPreviewBin "kanoxo-preview-dragon-transparent" "dragon" true)
              ];
            };
          };
        };
    };
}
