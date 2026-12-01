program ReefscapeSetup;

{ The installer of the Reefscape screensaver: one program to download and run.
  It carries Reefscape.scr inside itself (Setup.rc, written by build.ps1), installs it for the current user
  (no administrator rights), and is also the uninstaller. See SetupMain.pas. }

{$R 'Setup.res'}

uses
  SetupMain in 'SetupMain.pas';

begin
  RunSetup;
end.
