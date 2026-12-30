; Taskflow local installer (per-user, no admin rights required)
; Built by build.ps1, which stages the app into build\app\ and copies this script to build\.

!define APPNAME "Taskflow"
!define APPVERSION "1.0.0"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Taskflow"

Name "${APPNAME}"
OutFile "Taskflow-Setup.exe"
InstallDir "$LOCALAPPDATA\Taskflow"
InstallDirRegKey HKCU "${UNINSTALL_KEY}" "InstallLocation"
RequestExecutionLevel user
SetCompressor /SOLID lzma
Icon "app\taskflow.ico"
UninstallIcon "app\taskflow.ico"
Caption "${APPNAME} Setup"
BrandingText "${APPNAME} - local task workspace"

Page Directory
Page InstFiles

UninstPage UninstConfirm
UninstPage InstFiles

Section "Install ${APPNAME}"
  SetOutPath "$INSTDIR"

  ; Copy the portable Node.js runtime, app files and production dependencies.
  ; The bundled data folder contains only the reference CSV, never personal data.
  File /r "app\*.*"

  CreateDirectory "$INSTDIR\data"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateDirectory "$SMPROGRAMS\${APPNAME}"
  CreateShortCut "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk" "$INSTDIR\launcher.vbs" "" "$INSTDIR\taskflow.ico" 0 "" "" "Launch Taskflow locally"
  CreateShortCut "$SMPROGRAMS\${APPNAME}\Stop ${APPNAME}.lnk" "$INSTDIR\stop.vbs" "" "$INSTDIR\taskflow.ico" 0 "" "" "Stop the local Taskflow server"
  CreateShortCut "$SMPROGRAMS\${APPNAME}\Readme.lnk" "$INSTDIR\README.txt" "" "" 0 "" "" "Usage and backup instructions"
  CreateShortCut "$SMPROGRAMS\${APPNAME}\Uninstall ${APPNAME}.lnk" "$INSTDIR\Uninstall.exe" "" "$INSTDIR\Uninstall.exe" 0
  CreateShortCut "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\launcher.vbs" "" "$INSTDIR\taskflow.ico" 0 "" "" "Launch Taskflow locally"

  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${APPVERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "Taskflow"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" '"$INSTDIR\taskflow.ico"'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  ; Stop the local server launched by this installation only.
  nsExec::ExecToLog '"wscript.exe" //B //Nologo "$INSTDIR\stop.vbs"'

  Delete "$DESKTOP\${APPNAME}.lnk"
  Delete "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk"
  Delete "$SMPROGRAMS\${APPNAME}\Stop ${APPNAME}.lnk"
  Delete "$SMPROGRAMS\${APPNAME}\Readme.lnk"
  Delete "$SMPROGRAMS\${APPNAME}\Uninstall ${APPNAME}.lnk"
  RMDir "$SMPROGRAMS\${APPNAME}"

  DeleteRegKey HKCU "${UNINSTALL_KEY}"

  ; Remove the application, but keep $INSTDIR\data (the user's tasks and backups).
  Delete "$INSTDIR\Uninstall.exe"
  Delete "$INSTDIR\node.exe"
  Delete "$INSTDIR\launcher.vbs"
  Delete "$INSTDIR\stop.vbs"
  Delete "$INSTDIR\README.txt"
  Delete "$INSTDIR\package.json"
  Delete "$INSTDIR\package-lock.json"
  Delete "$INSTDIR\taskflow.ico"
  RMDir /r "$INSTDIR\server"
  RMDir /r "$INSTDIR\dist"
  RMDir /r "$INSTDIR\public"
  RMDir /r "$INSTDIR\node_modules"
  RMDir "$INSTDIR"
SectionEnd
