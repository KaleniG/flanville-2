{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, fluidsynth
, soundfont-generaluser-gs
, bash
, iproute2
  # Where the game is kept, e.g. "$HOME/Games/Flanville2".
  # null: ~/.local/share/flanville-2
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "FLANVILLE2_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity bash iproute2 fluidsynth
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FLANVILLE2_DIR="''${FLANVILLE2_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "flanville-2";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./flanville-2 ./icon.png ./frame.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "flanville-2";
      desktopName = "Flannville 2";
      comment = "The flan on an island, alone with a server of their own";
      exec = "flanville-2 choose";
      icon = "flanville-2";
      categories = [ "Game" ];
      startupWMClass = "fv2.exe";
      actions.full = { name = "Play in Full Screen"; exec = "flanville-2 play"; };
      actions.window = { name = "Play in a Small Window"; exec = "flanville-2 window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 flanville-2 $out/bin/flanville-2
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/flanville-2.png
    install -Dm755 frame.so $out/libexec/flanville-2/frame.so
    install -Dm755 cover $out/libexec/flanville-2/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/flanville-2 ${lib.escapeShellArgs wrapperArgs} --set FLANVILLE2_FRAME $out/libexec/flanville-2/frame.so --set FLANVILLE2_COVER $out/libexec/flanville-2/cover --set FLANVILLE2_SOUNDFONT ${soundfont-generaluser-gs}/share/soundfonts/GeneralUser-GS.sf2
  '';

  meta = {
    description = "Setup and launcher for Flannville 2 (2005) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/flanville-2";
    license = lib.licenses.mit;
    mainProgram = "flanville-2";
    platforms = [ "x86_64-linux" ];
  };
}
