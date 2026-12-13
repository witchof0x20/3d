{ stdenvNoCC, openscad }:

stdenvNoCC.mkDerivation {
  pname = "headphone-jack-mount";
  version = "0.1.0";
  src = ./.;

  nativeBuildInputs = [ openscad ];

  buildPhase = ''
    runHook preBuild
    for part in body jaw screw fit_test; do
      openscad -o headphone_jack_$part.stl -D "part=\"$part\"" headphone_jack_mount.scad
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out headphone_jack_*.stl
    runHook postInstall
  '';
}
