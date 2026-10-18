{ stdenvNoCC, openscad }:

stdenvNoCC.mkDerivation {
  pname = "meanwell-rack-mount";
  version = "0.1.0";
  src = ./.;

  nativeBuildInputs = [ openscad ];

  buildPhase = ''
    runHook preBuild
    openscad -o meanwell_shelf.stl -D 'part="shelf"' meanwell_mount.scad
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out meanwell_shelf.stl
    runHook postInstall
  '';
}
