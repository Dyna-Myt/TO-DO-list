Option Explicit

Dim shell, fso, appDir, dataDir, dbPath, nodeExe, serverJs, port, url, i
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

appDir = fso.GetParentFolderName(WScript.ScriptFullName)
dataDir = appDir & "\data"
If Not fso.FolderExists(dataDir) Then fso.CreateFolder dataDir
dbPath = dataDir & "\taskflow.db"

nodeExe = appDir & "\node.exe"
serverJs = appDir & "\server\index.mjs"
port = 3001
url = "http://127.0.0.1:" & port

If Not IsRunning() Then
    shell.CurrentDirectory = appDir
    shell.Environment("PROCESS")("TASKFLOW_DB") = dbPath
    shell.Environment("PROCESS")("NODE_ENV") = "production"
    shell.Environment("PROCESS")("HOST") = "127.0.0.1"
    shell.Environment("PROCESS")("PORT") = CStr(port)
    shell.Run """" & nodeExe & """ """ & serverJs & """ --production", 0, False

    For i = 1 To 60
        WScript.Sleep 250
        If IsRunning() Then Exit For
    Next
End If

If IsRunning() Then
    shell.Run url, 1, False
Else
    MsgBox "Taskflow could not start. Please try running Taskflow again or reinstalling it.", 16, "Taskflow"
End If

Function IsRunning()
    On Error Resume Next
    Dim req
    IsRunning = False
    Set req = CreateObject("WinHttp.WinHttpRequest.5.1")
    req.Open "GET", "http://127.0.0.1:" & port & "/api/health", False
    req.Send
    If Err.Number = 0 And req.Status = 200 Then IsRunning = True
    Err.Clear
    On Error GoTo 0
End Function
