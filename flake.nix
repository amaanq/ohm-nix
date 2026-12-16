{
  description = "Astral's Ohm Rust toolchain, packaged from its release tarballs";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      forAllSystems = lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forAllSystems (system: rec {
        ohm = nixpkgs.legacyPackages.${system}.callPackage ./nix/package.nix { };
        default = ohm;
      });

      checks = forAllSystems (system: {
        fmt =
          nixpkgs.legacyPackages.${system}.runCommand "ohm-nix-fmt-check"
            { nativeBuildInputs = [ nixpkgs.legacyPackages.${system}.nixfmt ]; }
            ''
              find ${./.} -name '*.nix' -exec nixfmt --check {} +
              touch $out
            '';
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              self.packages.${system}.ohm
              pkgs.nixfmt
              pkgs.nushell
            ];
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
