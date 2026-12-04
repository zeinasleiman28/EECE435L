# Lab 11 – Configuration and Deployment Tools

Folder: [lab11_Zeina_Sleiman](lab11_Zeina_Sleiman/)

Packages a "Hello, World from Zeina_Sleiman!" program in two installer formats:

| Format | Tool | Source | Output |
|---|---|---|---|
| MSI (Windows) | WiX Toolset v3 (`candle`, `light`) | `windows/HelloWorld.cs`, `windows/helloworld.wxs` | `helloworld_Zeina_Sleiman.msi` |
| DEB (Debian/Ubuntu) | `gcc`, `dpkg-deb` in WSL | `linux/helloworld.c`, `linux/control` | `helloworld_Zeina_Sleiman.deb` |

Both packages install the binary, `README.md`, and `user_guide.txt`.

See [lab11_Zeina_Sleiman/README.md](lab11_Zeina_Sleiman/README.md) for build, install, and run steps.

## Package structure

**MSI**
- *Directories* define where files go: `INSTALLFOLDER` = `C:\Program Files\HelloWorld_Zeina_Sleiman`, with `docs\` under it and a Start Menu folder.
- *Components* are the smallest units that Windows Installer installs, repairs, and removes. There is one per file (exe, README, user guide), and one for the Start Menu shortcuts.
- *Features* are the groups of components that the user selects: `ApplicationFeature` (exe + shortcuts) and `DocumentationFeature` (README + guide).
- *Product/Package* hold the metadata: name, version, manufacturer, UpgradeCode, and the summary information.

**DEB**
- The package tree mirrors the target filesystem: `usr/local/bin/helloworld` and `usr/share/doc/myapp/`.
- `DEBIAN/control` holds the metadata (Package, Version, Section, Priority, Architecture, Maintainer, Description). `dpkg` and `apt` use it to install, upgrade, and remove the package.
