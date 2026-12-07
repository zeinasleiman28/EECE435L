# Lab 11 – Configuration and Deployment Tools

Packages a "Hello, World from Zeina_Sleiman!" C program in two installer formats.

## Files

| File | Purpose |
|---|---|
| `helloworld_Zeina_Sleiman.msi` | Windows installer, built with WiX Toolset v5 |
| `helloworld_Zeina_Sleiman.deb` | Debian/Ubuntu package, built with `dpkg-deb` in WSL |
| `source.zip` | Source code: `hello.c`, `README.md` (compile and run steps), `user_guide.txt` |
| `control` | Copy of the `DEBIAN/control` file used in the DEB package |
| `screenshots/` | Proof of package creation, installation, execution, and metadata |

The same `hello.c` is compiled with MinGW `gcc` for Windows and with `gcc` for Linux.

## Install and run

**Windows**

```powershell
msiexec /i helloworld_Zeina_Sleiman.msi /qb
& "C:\Program Files\HelloWorld_Zeina_Sleiman\helloworld.exe"
```

**Ubuntu / WSL**

```bash
sudo dpkg -i helloworld_Zeina_Sleiman.deb
dpkg -l | grep myapp
helloworld
```

Both commands print `Hello, World from Zeina_Sleiman!`.

## Package structure

**MSI**
- *Package* holds the metadata: name `HelloWorld_Zeina_Sleiman`, version 1.0.0.0, manufacturer, UpgradeCode, and the summary information.
- *Directories* define where the files go: `INSTALLFOLDER` = `C:\Program Files\HelloWorld_Zeina_Sleiman`.
- *Components* are the smallest units that Windows Installer installs, repairs, and removes. There is one component for each file: the exe, the README, and the user guide.
- *Features* are the groups of components that the user installs: `MainProgram` (the exe) and `Documentation` (the README and the user guide).

**DEB**
- The package tree mirrors the target filesystem: `usr/local/bin/helloworld` and `usr/share/doc/myapp/`.
- `DEBIAN/control` holds the metadata (Package, Version, Section, Priority, Architecture, Maintainer, Description). `dpkg` and `apt` use it to install, upgrade, and remove the package.
