<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Flannville 2</h1>

*Flannville 2* (2005) by Scott Cawthon is an online role-playing game. Its server is gone; this
starts one on your own PC, so that you can still look around in it. This runs the Windows version on
Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Flanville 2.7z`. It is not in the git repository; the zip version of this project
has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `FV2.exe` | `354daf538164e5b84a4ba863ebda139f2038d32caeed655482d49748c7dbd773` |
| `cncs232.dll` | `4448cb76a65999e8122fbd1a430c1ee77d9949985be95bc37e11b26752951921` |
| `server.exe` | `a7e2c34b6a4154e37f880de13e77071567e58229e97319eae32f3fa52685bac0` |
| `Run Flanville 2.bat` | `12184b1954bb2b4ab16fde5d750f91f4ffb179a3935c88f1473e783ddb415ad8` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/flanville-2 -- install ~/Downloads/"Flanville 2.7z"
nix run github:KaleniG/flanville-2
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.flanville-2 = {
  url = "github:KaleniG/flanville-2";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.flanville-2.nixosModules.default ];
programs.flanville-2.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.flanville-2.homeManagerModules.default ];
programs.flanville-2.enable = true;
```

Rebuild, then install the game itself once:

```sh
flanville-2 install ~/Downloads/"Flanville 2.7z"
```

After that, *Flannville 2* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.flanville-2 = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/Flanville2"
                      # null: ~/.local/share/flanville-2
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.flanville-2`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland libxrandr-dev zenity iproute2 fluidsynth fluid-soundfont-gm
```

Then, in the folder with this README:

```sh
./flanville-2 install    # with the file or a folder behind it, if it is somewhere else
./flanville-2 menu       # adds it to your app menu
./flanville-2            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland libXrandr-devel zenity iproute fluidsynth fluid-soundfont-gm
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland libxrandr zenity iproute2 fluidsynth soundfont-fluid
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`, `zenity`, `ip` (iproute2), `fluidsynth` with a
sound font. Then use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `FV2.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

Press Enter in the title screen, type a name, click *connect*, and press Enter again at each
message. Arrow keys walk, Tab shows what you have. Escape or Alt + F4 leaves the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `flanville-2 play` or `flanville-2 window`. The game's picture has
640x480 points, and the window shows it at twice that size; for another size, put it behind, for
example `flanville-2 window 960x720`. The window needs a desktop with Wayland.

All commands:

```
flanville-2                  start the game; asks whether to use full screen or a window
flanville-2 play             start it in full screen
flanville-2 window [SIZE]    start it in a window, 1280x960 if you don't say how large
flanville-2                  play alone, with a server of its own
flanville-2 install [FILE]   set everything up
flanville-2 menu             add the game to the app menu (not needed on NixOS)
flanville-2 status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/flanville-2`; to keep it somewhere else, set
`FLANVILLE2_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything, delete
that folder and, if you used `menu`, also `~/.local/share/applications/flanville-2.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/flanville-2.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The server.** The game was made to be played over the internet, and its server is long gone. But
the program of the server came with the game. So the script starts both in a network of their own
(`unshare`), in which your PC has the addresses where the game looks for the server. Nothing leaves
your PC, and there are no other players. Some systems don't allow such networks for everybody, for
example Ubuntu since 24.04; there, the game starts without a server.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**A screen of its own.** Wine draws the enlarged picture of this game at the left edge of the
screen, but the mouse acts as if it was in the middle. So the script starts the game in an X server
of its own (`Xwayland`, in full screen), where it can move the window to the middle. This needs a
desktop with Wayland; elsewhere, the game starts without it.

**The music.** It is MIDI: only notes, no sound. Windows has a synthesizer that plays them, Wine
doesn't. So the script starts [FluidSynth](https://www.fluidsynth.org) together with the game. The
instruments come from a sound font: with Nix, that is [GeneralUser
GS](https://schristiancollins.com/generaluser.php), elsewhere the one of your system, so the music
may sound a bit different there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/flanville-2/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- GeneralUser GS, which only the Nix package uses: © S. Christian Collins, under
  [its own free license](https://github.com/mrbumpy409/GeneralUser-GS/blob/main/documentation/LICENSE.txt).

`./make-zip "Flanville 2.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
