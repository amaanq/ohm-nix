# ohm-nix

Nix flake for [Ohm](https://github.com/astral-experiments/ohm), Astral's
experimental Rust toolchain fork. It repackages the prebuilt release tarballs
for `x86_64-linux` and `aarch64-darwin` and patches them to run on NixOS.

```nix
{
  inputs.ohm.url = "github:amaanq/ohm-nix";
}
```

`ohm.packages.${system}.default` puts `cargo`, `rustc`, `clippy`, and `rustfmt`
on `PATH`. Rustup is not involved, so call `cargo check` directly where the
upstream README says `cargo +ohm check`.

The bundled Wild linker is used through the system `cc`, so keep a C compiler in
the same shell.

`nix/sources.json` pins the release. `.github/workflows/update.yml` checks
Astral's installer every 6 hours and opens a PR when it moves.
