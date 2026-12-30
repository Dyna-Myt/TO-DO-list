Taskflow - Local Task Workspace
================================

STARTING TASKFLOW
  Double-click the "Taskflow" shortcut on your Desktop or in the Start menu.
  Your browser will open http://127.0.0.1:3001 automatically.
  Nothing else needs to be installed - Node.js is included.

YOUR DATA
  All tasks, accounts, settings, and backups are stored on this computer in:
    %LOCALAPPDATA%\Taskflow\data\taskflow.db
  No cloud service is used. Your data never leaves your computer.

  The app saves changes automatically. Closing the browser or shutting down
  your PC does not delete anything.

BACKING UP
  Open the Start menu -> Taskflow -> Stop Taskflow first, then copy the whole
  "data" folder to a safe place. Include all files in it (taskflow.db,
  taskflow.db-wal, taskflow.db-shm, and backups).

STOPPING TASKFLOW
  Start menu -> Taskflow -> Stop Taskflow

UNINSTALLING
  Windows Settings -> Apps -> Installed apps -> Taskflow -> Uninstall
  Your "data" folder is kept so you can reinstall without losing anything.
  To remove everything, delete %LOCALAPPDATA%\Taskflow manually afterwards.

TROUBLESHOOTING
  If the browser does not open, double-click "launcher.vbs" inside the
  install folder. If port 3001 is already in use by another program, close it
  and try again.
