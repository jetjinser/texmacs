{
  description = "GNU TeXmacs development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
        qt = pkgs.qt5;
      in
      {
        devShells.default = pkgs.mkShell {
          stdenv = pkgs.clangStdenv;
          buildInputs =
            (with qt; [
              qtbase
              qtsvg
              wrapQtAppsHook
            ])
            ++ (with pkgs; [
              guile_1_8
              pkg-config
              xdg-utils
              cmake

              ghostscriptX
              freetype
              libjpeg
              sqlite
              python3
            ]);
        };
      }
    );
}
