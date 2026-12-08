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

        mkDevShell =
          extraPackages:
          pkgs.mkShell {
            packages =
              (with pkgs; [
                typst
                typstyle
                diff-pdf
                poppler-utils
                python3
                watchexec
                just
                prek
                nil
                nixfmt
                deadnix
                statix
              ])
              ++ extraPackages;

            # Libertine/Biolinum come from TeX Live's `libertine` package, the files LaTeX
            # uses; unlike nixpkgs' `libertine` it includes Biolinum Bold Oblique
            # (LinBiolinum_RBO), which acmart uses for bold italic sans text.
            TYPST_FONT_PATHS = pkgs.lib.concatStringsSep ":" [
              (pkgs.lib.makeSearchPath "share/fonts" (
                with pkgs;
                [
                  inconsolata
                  libertinus
                  lmodern
                ]
              ))
              "${pkgs.texlivePackages.libertine.tex}/fonts/opentype"
            ];
          };
      in
      {
        formatter = pkgs.nixfmt;

        devShells = {
          default = mkDevShell [ ];
          latex = mkDevShell (
            with pkgs;
            [
              texliveFull
              python3Packages.pygments
            ]
          );
        };
      }
    );
}
