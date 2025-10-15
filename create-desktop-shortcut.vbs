' Create Desktop Shortcut for Katten Partners App
' This script creates a desktop shortcut that runs the batch file

Set WshShell = CreateObject("WScript.Shell")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' Get the desktop path
DesktopPath = WshShell.SpecialFolders("Desktop")

' Create shortcut for the batch file version
Set BatchShortcut = WshShell.CreateShortcut(DesktopPath & "\Katten Partners App.lnk")
BatchShortcut.TargetPath = "c:\Code\KattenLaw\start-katten-app.bat"
BatchShortcut.WorkingDirectory = "c:\Code\KattenLaw"
BatchShortcut.Description = "Start Katten Partners Application (Fullscreen)"
BatchShortcut.IconLocation = "c:\Code\KattenLaw\img\katten-logo-white.svg,0"
BatchShortcut.WindowStyle = 1 ' Normal window
BatchShortcut.Save

' Create shortcut for the PowerShell version
Set PSShortcut = WshShell.CreateShortcut(DesktopPath & "\Katten Partners App (PS).lnk")
PSShortcut.TargetPath = "powershell.exe"
PSShortcut.Arguments = "-ExecutionPolicy Bypass -File ""c:\Code\KattenLaw\start-katten-app.ps1"""
PSShortcut.WorkingDirectory = "c:\Code\KattenLaw"
PSShortcut.Description = "Start Katten Partners Application (PowerShell Version)"
PSShortcut.IconLocation = "c:\Code\KattenLaw\img\katten-logo-white.svg,0"
PSShortcut.WindowStyle = 1 ' Normal window
PSShortcut.Save

' Show success message
MsgBox "Desktop shortcuts created successfully!" & vbCrLf & vbCrLf & _
       "Two shortcuts have been created on your desktop:" & vbCrLf & _
       "1. 'Katten Partners App' - Batch file version" & vbCrLf & _
       "2. 'Katten Partners App (PS)' - PowerShell version" & vbCrLf & vbCrLf & _
       "Both will start the server and open the app in fullscreen.", _
       64, "Shortcuts Created"
