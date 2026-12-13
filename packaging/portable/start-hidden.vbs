' Sunshine portable - hidden launcher
' Starts sunshine.exe with NO console window (window style 0 = hidden).
Option Explicit
Dim sh, fso, wd, exe, conf
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
wd = fso.GetParentFolderName(WScript.ScriptFullName)
conf = """" & wd & "\config\sunshine.conf"""
exe = """" & wd & "\sunshine.exe"" " & conf
sh.CurrentDirectory = wd
sh.Run exe, 0, False
Set sh = Nothing
Set fso = Nothing
