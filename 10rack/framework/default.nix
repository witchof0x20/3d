{ stdenvNoCC, openscad }:

stdenvNoCC.mkDerivation {
  pname = "framework-rack-mount";
  version = "0.1.0";
  src = ./.;

  nativeBuildInputs = [ openscad ];

  buildPhase = ''
    runHook preBuild
    for part in frame sled wifi_tab; do
      openscad -o "framework_$part.stl" -D "part=\"$part\"" framework_mount.scad
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out framework_*.stl
    runHook postInstall
  '';
}
