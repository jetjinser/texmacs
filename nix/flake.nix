{
  description = "GNU TeXmacs development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";

    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.devshell.flakeModule ];

      perSystem =
        { pkgs, system, ... }:
        {
          devshells.default =
            let
              qt = pkgs.qt5;
            in
            {
              imports = [ "${inputs.devshell}/extra/language/c.nix" ];
              packages =
                (with qt; [
                  qtbase
                  qtsvg
                  qttools
                ])
                ++ (with pkgs; [
                  pkg-config
                  gnumake
                  cmake

                  python3

                  gmp
                  mpfr

                  aspell
                  ghostscriptX
                  texliveSmall
                ]);
              # language.c.compiler = pkgs.gcc;
              language.c = {
                includes =
                  (with qt; [
                    qtbase
                    qtsvg
                  ])
                  ++ (with pkgs; [
                    guile_1_8.dev
                    freetype.dev
                    gmp.dev
                    mpfr.dev
                    libjpeg.dev
                    sqlite.dev
                  ]);
                libraries = with pkgs; [
                  gmp
                  mpfr
                  freetype
                  sqlite
                  libjpeg
                ];
              };
              env = [
                (
                  let
                    inherit (qt.qtbase) qtPluginPrefix;
                    qtPlugins = "${qt.qtbase}/${qtPluginPrefix}";
                  in
                  {
                    name = "QT_PLUGIN_PATH";
                    value = pkgs.lib.escapeShellArg qtPlugins;
                  }
                )
                # {
                #   name = "CMAKE_PREFIX_PATH";
                #   value = "${pkgs.qt5.qtbase}/lib/cmake";
                # }
              ];
            };
        };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
    };
}
