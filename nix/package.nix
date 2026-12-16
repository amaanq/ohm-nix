{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  libgcc,
  zlib,
}:
let
  sources = lib.importJSON ./sources.json;
  inherit (stdenvNoCC.hostPlatform) isLinux system;
  target = stdenvNoCC.hostPlatform.rust.rustcTarget;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ohm";
  version = lib.removePrefix "ohm-" sources.version;

  src = fetchurl {
    url = "https://labs.astral.sh/ohm/releases/ohm-${finalAttrs.version}/ohm-${finalAttrs.version}-${target}.tar.gz";
    sha256 = sources.sha256.${system} or (throw "unsupported system ${system}");
  };

  strictDeps = true;

  nativeBuildInputs = lib.optionals isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals isLinux [
    libgcc
    zlib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    bash ./install.sh --prefix="$out" --disable-ldconfig --without=rust-docs
    rm "$out"/lib/rustlib/{install.log,uninstall.sh}
    runHook postInstall
  '';

  meta = {
    description = "Experimental fork of the Rust toolchain for fast local development";
    homepage = "https://github.com/astral-experiments/ohm";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources.sha256;
    mainProgram = "cargo";
  };
})
