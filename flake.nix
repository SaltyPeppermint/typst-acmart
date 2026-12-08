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
                watchexec
                just
                prek
                nil
                nixfmt
                deadnix
                statix
              ])
              ++ extraPackages;

            TYPST_FONT_PATHS = pkgs.lib.makeSearchPath "share/fonts" (
              with pkgs;
              [
                inconsolata
                libertine
                libertinus
                lmodern
              ]
            );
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
