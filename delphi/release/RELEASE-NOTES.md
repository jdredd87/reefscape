## New in 1.0.2

- **The snapping shrimp gets around.** On a reef that spans several monitors there are several sponges. The shrimp now visits them in turn, in a random order, and never the same one twice running. Before, it could keep choosing the same sponge, or one that lay off the edge of the picture.

## New in 1.0.1

- **An installer.** One file to download and run; see below.
- **Lights sit at their own depth.** At night, Scuba Steve's torch beam, the submarine's headlight and the anglerfish's glowing lure used to shine over animals and corals that were nearer to you than they were. Nearer things now pass in front of the light, as they should. The beams look a little softer as a result, since they are now seen through the water in front of them.

To update: run the new installer over the old one. If you installed from a zip, replace the file(s) with the new ones. Your settings are kept either way.

---

Reefscape for Windows, the animated coral reef screensaver: fish, sharks, turtles, jellyfish, a moray eel, garden eels, Scuba Steve the diver and more, with day and night following your PC's clock.

![One reef across four monitors](https://raw.githubusercontent.com/jdredd87/reefscape/main/delphi/docs/wide-reef.jpg)

## The easy way: the installer

1. Download **Reefscape-Setup-1.0.2.exe** and run it.
2. Windows may show "Windows protected your PC", because the file is not signed with a paid publisher certificate. Click **More info**, then **Run anyway**.
3. Click **Install**. With the box "Make Reefscape my screensaver now" ticked, Screen Saver Settings opens with Reefscape chosen: set **Wait** to the minutes of idle time you want and click **OK**.

That is all. It installs the screensaver (the VCL build, the same `Reefscape.scr` as in the zip) for your Windows account only, so it never asks for an administrator password.

- **Settings:** in Screen Saver Settings, click **Settings...**.
- **If you later pick another screensaver** and want Reefscape back, open **Reefscape screensaver** in the Start menu.
- **Update:** run a newer installer over the old one.
- **Remove:** Settings > Apps > Installed apps > Reefscape screensaver > Uninstall (or run the installer again and click **Remove**). This also deletes your saved Reefscape settings.

### The FMX flavour has an installer too

**Reefscape-Setup-FMX-1.0.2.exe** works the same way and installs the FMX build: the screensaver, plus the reef as a program in a window (**Reefscape (FMX)** in the Start menu). It goes in a folder of its own and is listed as *Reefscape screensaver (FMX)*, so it can sit beside the other one. The two share their settings, which are deleted when the last of them is removed.

## Or a zip: which download?

| Download | What you get | Choose it if |
|---|---|---|
| **Reefscape-Setup-1.0.2.exe** (about 9 MB) | The installer described above | You just want the screensaver. **Most people want this one.** |
| **Reefscape-Setup-FMX-1.0.2.exe** (about 22 MB) | The installer of the FMX flavour | You also want the reef as a program in a window, or prefer the Skia-drawn build. |
| **Reefscape-VCL-1.0.2-win64.zip** (4.6 MB) | `Reefscape.scr`, one self-contained file | You want the single screensaver file, to place and install by hand. |
| **Reefscape-FMX-1.0.2-win64.zip** (25.8 MB) | `ReefscapeFMX.scr`, `ReefscapeFMX.exe` and `sk4d.dll` (three files that must stay together) | You want the FMX files themselves, to place and install by hand. |

Both show the same reef and share the same settings. Both need 64-bit Windows 10 or 11. Each zip has a `README.txt` with the full instructions below.

## Install the VCL screensaver from the zip

1. Download **Reefscape-VCL-1.0.2-win64.zip**. Before unpacking, right-click the zip, choose **Properties**, tick **Unblock** at the bottom and click OK (this stops Windows blocking the file inside).
2. Unpack it and put `Reefscape.scr` somewhere it can stay, for example a folder `C:\Reefscape`. Windows remembers where the file is, so don't leave it in Downloads if you tidy that folder.
3. Right-click `Reefscape.scr` and choose **Install**. Screen Saver Settings opens with Reefscape selected.
4. Set **Wait** to the minutes of idle time you want and click **OK**.

To try it without installing, right-click the file and choose **Test**. Move the mouse or press a key to close it.

## Install the FMX version

1. Download **Reefscape-FMX-1.0.2-win64.zip** and unblock the zip as above.
2. Unpack all three files into one folder where they can stay, for example `C:\ReefscapeFMX`. **`sk4d.dll` must be in the same folder as the `.scr` and `.exe`**; neither starts without it.
3. As a screensaver: right-click `ReefscapeFMX.scr`, choose **Install**, set **Wait**, click **OK**.
4. As a program: double-click `ReefscapeFMX.exe`. **F** or **F11** = full screen, **S** or right-click = settings, **Esc** = leave full screen or close.

## "Windows protected your PC"

These files are not signed with a paid publisher certificate, so Windows SmartScreen may warn the first time you open one. Click **More info**, then **Run anyway**. You can check a download against `SHA256SUMS.txt`:

```
Get-FileHash .\Reefscape-VCL-1.0.2-win64.zip -Algorithm SHA256
```

## Settings

Right-click the `.scr` and choose **Configure**, or click **Settings...** in Screen Saver Settings.

- **Time of day:** follow the clock (default), always day, always sunset, always night, or a fast day/night cycle.
- **Clock:** off (default), time, date, or both. It changes corner every few minutes to avoid burn-in.
- **How many animals:** a few (default), some, or lots.
- **More than one screen:**
  - *One wide reef across all screens* (default): the reef stretches over every monitor and the animals swim from one to the next. Ultrawide monitors get a longer reef the same way.
  - *The same reef on every screen*
  - *A different reef on each screen*
  - *Main screen only*: the other screens go black.
  - Whichever you choose, the date and time show on the main screen only.
- **Animals and events:** tick or untick each of the 25 animals and events.

## Remove (zip installs)

1. In Screen Saver Settings pick another screensaver or **(None)** and click OK.
2. Delete the file(s).
3. Optional: the settings are in the registry under `HKEY_CURRENT_USER\Software\Reefscape`.

## Good to know

- The artwork is drawn for 1920 × 1080; on a 4K monitor it is enlarged and a little soft.
- With several monitors on an older graphics chip, *Main screen only* or *The same reef on every screen* is lighter than the default.
- The FMX version is built for Windows here. Its source also targets FireMonkey's other platforms, but those have not been built or tested.
- The installers were tested by installing and uninstalling without their windows (the first one also by choosing Reefscape, which opened Screen Saver Settings with it chosen); the FMX installer's window was not clicked through by hand before release.
- Installing through Screen Saver Settings and the small preview there follow the standard Windows screensaver switches (`/s`, `/c`, `/p`), which were tested directly; the Settings dialog itself was not driven during testing. Please open an issue if anything misbehaves.

## Command line

For testing, both take `/s` (full screen), `/w` (window), `/c` (settings) and options such as `hour=23`, `show=puffer`, `screens=each`. Windows always starts a `.scr` full screen, so use `ReefscapeFMX.exe`, or a copy of `Reefscape.scr` renamed to `.exe`. The READMEs list every option.

Source and build instructions: [`delphi/README.md`](https://github.com/jdredd87/reefscape/blob/main/delphi/README.md). The Roku version of Reefscape is in the Roku Streaming Store.
