# Spotify over Citrix

Keep the Spotify miniplayer visible (and draggable) on top of a maximised
Citrix Desktop Viewer session on Windows.

## The problem

Citrix Desktop Viewer grabs the Windows "topmost" flag when maximised, so
always-on-top windows — including the Spotify miniplayer, even pinned with
PowerToys Always On Top — get buried underneath it.

Older tools such as [CtxNotTopmost](https://github.com/scara1701/CtxNotTopmost)
solved this for the old Citrix process (`CDViewer`), but current Citrix
Workspace uses `Citrix.DesktopViewer.App`, so they never trigger.

## The fix

`SpotifyOverCitrix.ps1` is a small PowerShell watcher. Once a second it:

1. Checks whether a `Citrix.DesktopViewer.App` window has the topmost flag.
2. If so, removes Citrix's topmost flag.
3. Raises Spotify's windows to topmost **without activating/focusing them**
   (`SWP_NOACTIVATE`), so the miniplayer stays draggable instead of the
   focus fight stealing your drag.

It does nothing while Citrix isn't topmost, makes no network calls, and
reads no files. It only enumerates visible window titles/process names
locally to find the Citrix and Spotify windows.

## Usage

```powershell
powershell -ExecutionPolicy Bypass -File .\SpotifyOverCitrix.ps1
```

- Leave the PowerShell window open (minimised is fine) while you use Citrix.
- Maximise Citrix — within about a second the miniplayer pops back on top.
- Press `Ctrl+C` in the PowerShell window to stop the watcher.
- Tip: pin the miniplayer with PowerToys Always On Top (`Win+Ctrl+T`) as
  well, so it also stays above normal windows outside Citrix.

## Notes

- Windows only. Tested with Citrix Workspace's `Citrix.DesktopViewer.App`
  process and the Spotify desktop app miniplayer.
- The main Spotify window is raised along with the miniplayer (they're the
  same process). Leave the main window behind Citrix, or shrink it to a
  corner.
- Check your workplace policy before running window-manipulation tools
  alongside a work Citrix session.

## Credit

Adapted from [CtxNotTopmost](https://github.com/scara1701/CtxNotTopmost)
by scara1701 (MIT licensed) — same idea, rewritten in PowerShell for the
current Citrix process name, with no-focus-stealing window raises.
