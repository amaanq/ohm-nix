{
  description = "Astral's Ohm Rust toolchain";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = builtins.attrNames (lib.importJSON ./nix/sources.json).sha256;
      eachSystem = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      nixFiles = lib.fileset.toList (lib.fileset.fileFilter (file: file.hasExt "nix") ./.);
    in
    {
      packages = eachSystem (
        pkgs:
        let
          ohm = pkgs.callPackage ./nix/package.nix { };
        in
        {
          inherit ohm;
          default = ohm;
        }
      );

      checks = eachSystem (pkgs: {
        fmt = pkgs.runCommand "ohm-nix-fmt-check" { } ''
          ${lib.getExe pkgs.nixfmt} --check ${lib.escapeShellArgs nixFiles}
          touch $out
        '';
      });

      devShells = eachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.ohm
            pkgs.nixfmt
            pkgs.nushell
          ];
        };
      });

      formatter = eachSystem (pkgs: pkgs.nixfmt-tree);
    };
}
