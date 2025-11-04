{
  description = "AtCoder Haskell Development Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # 最小限の構成
            ghc
            cabal-install
            haskell-language-server

            # ツール
            hlint
            ormolu
          ];

          shellHook = ''
            echo "AtCoder Haskell development environment"
            echo "GHC: $(ghc --version)"
            echo "Cabal: $(cabal --version | head -1)"
            echo "HLS: $(haskell-language-server-wrapper --version 2>&1 | head -1)"
          '';
        };
      }
    );
}
