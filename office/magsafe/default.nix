{ stdenvNoCC, openscad }:

stdenvNoCC.mkDerivation {
  pname = "magsafe-stand";
  version = "0.1.0";
  src = ./.;

  nativeBuildInputs = [ openscad ];

  buildPhase = ''
    runHook preBuild
    openscad -o magsafe_stand.stl -D 'part="stand"' magsafe_stand.scad
    openscad -o magsafe_fit_test.stl -D 'part="fit_test"' magsafe_stand.scad
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out magsafe_stand.stl magsafe_fit_test.stl
    runHook postInstall
  '';
}
