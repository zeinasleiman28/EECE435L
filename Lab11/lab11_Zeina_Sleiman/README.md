# HelloWorld Zeina Sleiman

EECE 435L Lab 11: Configuration and Deployment Tools.

A small console program that prints `Hello, World from Zeina_Sleiman!`.
There are two versions: C# for Windows (packaged as an MSI) and C for Linux (packaged as a DEB).

| Path | Content |
|---|---|
| `windows/HelloWorld.cs` | Windows application (C#) |
| `windows/helloworld.wxs` | WiX v3 installer source |
| `windows/build_msi.ps1` | Builds the .exe and the .msi |
| `linux/helloworld.c` | Linux application (C) |
| `linux/control` | Debian package metadata |
| `linux/build_deb.sh` | Builds the binary and the .deb |
| `user_guide.txt` | Help document (installed with the app) |

## Windows: compile and run

The C# compiler comes with Windows (.NET Framework 4.x):

```
cd windows
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /platform:x64 /out:build\helloworld.exe HelloWorld.cs
build\helloworld.exe
```

## Windows: build the MSI

You need WiX Toolset v3.14. Use either of these:

- Zip, no install or admin rights needed: https://github.com/wixtoolset/wix3/releases/download/wix3141rtm/wix314-binaries.zip
- Installer: `winget install WiXToolset.WiXToolset` (needs administrator rights and the .NET 3.5 Windows feature)

```
cd windows
.\build_msi.ps1                      # WiX installed
.\build_msi.ps1 -WixDir C:\path\wix  # WiX from the zip
```

Output: `helloworld_Zeina_Sleiman.msi`.

Install with `msiexec /i helloworld_Zeina_Sleiman.msi /qb`, or double-click the file.
Then run:

```
"C:\Program Files\HelloWorld_Zeina_Sleiman\helloworld.exe"
```

## Linux (WSL Ubuntu): compile and run

```
sudo apt install gcc dpkg-dev
cd linux
gcc -o helloworld helloworld.c
./helloworld
```

## Linux: build and install the DEB

```
cd linux
bash build_deb.sh                     # writes ../helloworld_Zeina_Sleiman.deb
cd ..
sudo dpkg -i helloworld_Zeina_Sleiman.deb
dpkg -l | grep helloworld
helloworld
```

Uninstall with `sudo dpkg -r helloworld-zeina-sleiman`.
