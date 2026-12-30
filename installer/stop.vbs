Option Explicit

Dim fso, appDir, wmi, procs, proc
Set fso = CreateObject("Scripting.FileSystemObject")
appDir = fso.GetParentFolderName(WScript.ScriptFullName)

Set wmi = GetObject("winmgmts:\\.\root\cimv2")
Set procs = wmi.ExecQuery("SELECT ProcessId, CommandLine FROM Win32_Process WHERE Name = 'node.exe'")

For Each proc In procs
    If Not IsNull(proc.CommandLine) Then
        If InStr(1, proc.CommandLine, appDir & "\server\index.mjs", vbTextCompare) > 0 Then
            proc.Terminate()
        End If
    End If
Next
