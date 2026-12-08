{
  description = "typst-acmart dev shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        fonts = with pkgs; [
          inconsolata
          libertine
          libertinus
          lmodern
        ];

        commonPackages =
          (with pkgs; [
            typst
            typstyle
            diff-pdf
            watchexec
            just
            prek
            nil
            nixd
            nixfmt
            deadnix
            statix
          ])
          ++ fonts
          ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            pkgs.xvfb-run
          ];

        fontEnv = {
          FONTCONFIG_FILE = pkgs.makeFontsConf {
            fontDirectories = fonts;
          };
          TYPST_FONT_PATHS = pkgs.lib.makeSearchPath "share/fonts" fonts;
        };
      in
      {
        formatter = pkgs.nixfmt;

        devShells = {
          default = pkgs.mkShell (
            fontEnv
            // {
              packages = commonPackages;
            }
          );

          latex = pkgs.mkShell (
            fontEnv
            // {
              packages =
                commonPackages
                ++ (with pkgs; [
                  texliveFull
                  python3Packages.pygments
                ]);
            }
          );
        };
      }
    );
}
