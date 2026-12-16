{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  zlib,
}:
let
  sources = lib.importJSON ./sources.json;
  target = stdenv.hostPlatform.rust.rustcTarget;
in
stdenv.mkDerivation {
  pname = "ohm";
  version = lib.removePrefix "ohm-" sources.version;

  src = fetchurl {
    url = "https://labs.astral.sh/ohm/releases/${sources.version}/${sources.version}-${target}.tar.gz";
    sha256 = sources.sha256.${stdenv.hostPlatform.system};
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
    zlib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    bash ./install.sh --prefix=$out --disable-ldconfig --without=rust-docs
    rm $out/lib/rustlib/{install.log,uninstall.sh}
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
}
