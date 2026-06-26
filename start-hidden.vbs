' Starts claude-notify.ps1 with no visible console window.
' Double-click this file, or drop a shortcut to it in shell:startup to autostart at logon.
' Resolves its own folder, so it works wherever the repo is cloned.
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh  = CreateObject("WScript.Shell")
here = fso.GetParentFolderName(WScript.ScriptFullName)
script = here & "\claude-notify.ps1"

exe = "powershell.exe"
On Error Resume Next
' Prefer PowerShell 7 (pwsh) if available; otherwise fall back to Windows PowerShell.
If sh.Run("cmd /c where pwsh >nul 2>nul", 0, True) = 0 Then exe = "pwsh.exe"
On Error Goto 0

sh.Run exe & " -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & script & """", 0, False
