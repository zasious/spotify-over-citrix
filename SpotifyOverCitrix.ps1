# SpotifyOverCitrix - keeps the Spotify miniplayer above Citrix Desktop Viewer.
# Every second: if the Citrix window is topmost, remove its topmost flag
# and raise Spotify windows without stealing focus. Ctrl+C to stop.
# Adapted from CtxNotTopmost by scara1701 (MIT):
# https://github.com/scara1701/CtxNotTopmost
Add-Type @"
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
public class WinTop {
  [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] static extern IntPtr SetWindowPos(IntPtr h, int after, int x, int y, int cx, int cy, int flags);
  [DllImport("user32.dll")] static extern bool EnumDesktopWindows(IntPtr d, EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Auto)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  delegate bool EnumProc(IntPtr h, IntPtr p);
  public static List<IntPtr> WindowsOf(string procName) {
    var list = new List<IntPtr>();
    EnumDesktopWindows(IntPtr.Zero, (h, p) => {
      if (!IsWindowVisible(h)) return true;
      var sb = new StringBuilder(255);
      if (GetWindowText(h, sb, 256) == 0) return true;
      uint pid; GetWindowThreadProcessId(h, out pid);
      try { if (Process.GetProcessById((int)pid).ProcessName.Equals(procName, StringComparison.OrdinalIgnoreCase)) list.Add(h); } catch {}
      return true;
    }, IntPtr.Zero);
    return list;
  }
  public static bool IsTopMost(IntPtr h) { return (GetWindowLong(h, -20) & 0x8) == 0x8; }
  public static void RemoveTopMost(IntPtr h) { SetWindowPos(h, -2, 0, 0, 0, 0, 0x13); }
  public static void SetTopMost(IntPtr h) { SetWindowPos(h, -1, 0, 0, 0, 0, 0x13); }
}
"@
Write-Host "Watching Citrix.DesktopViewer.App - Ctrl+C to stop"
while ($true) {
  $revoked = $false
  foreach ($h in [WinTop]::WindowsOf("Citrix.DesktopViewer.App")) {
    if ([WinTop]::IsTopMost($h)) { [WinTop]::RemoveTopMost($h); $revoked = $true }
  }
  if ($revoked) {
    foreach ($h in [WinTop]::WindowsOf("Spotify")) { [WinTop]::SetTopMost($h) }
    Write-Host "$(Get-Date -Format HH:mm:ss) Citrix topmost removed, Spotify raised"
  }
  Start-Sleep -Seconds 1
}
