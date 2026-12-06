{
  description = "Project Acrithis";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-utils.url = "github:numtide/flake-utils";

    fenix.url = "github:nix-community/fenix";

    lean4-nix.url = "github:lenianiva/lean4-nix";
    lean4-nix.inputs.nixpkgs.follows = "nixpkgs";

    mk-script.url = "github:givikuna/nix-mkScript";
  };

  outputs =
    {
      self,
      nixpkgs,
      fenix,
      flake-utils,
      lean4-nix,
      mk-script,
    }:
    flake-utils.lib.eachDefaultSystem (system: {
      devShells.default =
        let
          pkgs = import nixpkgs {
            inherit system;

            overlays = [
              (lean4-nix.readToolchainFile ./lean-toolchain)
            ];
          };
          mkScript = mk-script.lib.mkScript pkgs { };
        in
        pkgs.mkShell {
          buildInputs =
            let
              rustToolchain = fenix.packages.${system}.complete.toolchain;
            in
            with pkgs;
            [
              # rust
              rustToolchain

              # lean4
              lean.lean-all
              lean-lsp-mcp
              elan

              # nix
              nixfmt

              # containerization
              docker

              # build
              just
              just-formatter
              just-lsp

              # scripts
              elvish

              sqlite
              sqls
              sql-formatter

              marp-cli

              pup

              (mkScript "mkMarp" "./scripts/mkMarp.sh")
              (mkScript "mkSvg" "./scripts/mkSvg.nu")
            ];

          shellHook = ''
            echo "sup"
          '';
        };
    });
}
