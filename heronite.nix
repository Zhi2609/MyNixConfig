{ pkgs, ... }:

let
  pname = "heronite";
  version = "2.1.0";

  src = pkgs.fetchurl {
    url = "https://github.com/RafaelGoulartB/Heronite/releases/download/v${version}/Heronite-x86_64.AppImage";
    hash = "sha256-iiHARhvABH+nYEFMKaU+B4ShKilmsVHhHnimgK/pZys=";
  };

  appimageContents = pkgs.appimageTools.extract {
    inherit pname version src;
  };
in
pkgs.appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/app.heronite.Heronite.desktop \
      $out/share/applications/app.heronite.Heronite.desktop
    substituteInPlace $out/share/applications/app.heronite.Heronite.desktop \
      --replace-fail 'Exec=heronite-rs' 'Exec=${pname}'
    install -m 444 -D ${appimageContents}/usr/share/icons/hicolor/256x256/apps/app.heronite.Heronite.png \
      $out/share/icons/hicolor/256x256/apps/app.heronite.Heronite.png
  '';

  meta = {
    description = "Every game you own, on Linux, in one native launcher";
    homepage = "https://heronite.app/";
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
}
