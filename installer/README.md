# Windows local installer

`Taskflow-Setup.exe` is distributed via [GitHub Releases](https://github.com/Dyna-Myt/TO-DO-list/releases). It installs a
fully local copy of Taskflow for one Windows user:

- Bundles a portable Node.js 24 runtime, the built frontend, the Express API, and
  production dependencies — the person installing it does not need Node.js, npm, or Git.
- Installs to `%LOCALAPPDATA%\Taskflow` with a Desktop shortcut and Start menu entries.
- Stores all tasks, accounts, settings, and backups in
  `%LOCALAPPDATA%\Taskflow\data\taskflow.db` on that computer. Nothing is sent to a server.
- Uninstalling keeps the `data` folder, so reinstalling does not lose data.
- No personal database or backups from the developer's machine are bundled.

## Building the installer

On Windows with Node.js 22.5+ and [NSIS 3.x](https://nsis.sourceforge.io/Download) installed:

```powershell
.\installer\build.ps1
```

The script downloads the official `node.exe` (v24.22.3), builds the frontend,
installs production-only dependencies, stages everything into a temporary folder,
and compiles `installer\Taskflow-Setup.exe` with `installer\taskflow.nsi`.

Files here:

| File | Purpose |
| --- | --- |
| `taskflow.nsi` | NSIS installer/uninstaller script |
| `launcher.vbs` | Starts the local server hidden and opens the browser |
| `stop.vbs` | Stops the local server launched by this installation |
| `README.txt` | End-user guide bundled into the install folder |
| `build.ps1` | Reproducible build script |
