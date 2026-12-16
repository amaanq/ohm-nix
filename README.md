# ohm-nix

Nix flake for [Ohm](https://github.com/astral-experiments/ohm) on
`x86_64-linux` and `aarch64-darwin`.

```nix
{
  inputs.ohm.url = "github:amaanq/ohm-nix";
}
```

`packages.${system}.default` provides `cargo`, `rustc`, `rustdoc`, `clippy`,
and `rustfmt` without rustup, so run `cargo` directly instead of `cargo +ohm`.
Ohm invokes its bundled Wild linker through `cc`, so keep a C compiler in the
same shell.

Releases are pinned in `nix/sources.json` and checked every 6 hours.
