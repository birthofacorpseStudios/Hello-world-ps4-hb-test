# PS4 Hello World - Safe Test

FLAT REPO - everything at root except .github/workflows/

Files:
- main.c = safe hello world, CIRCLE to exit + 30s auto-exit, no system writes
- Makefile = builds OELF -> eboot.bin -> PKG
- build.yml is in .github/workflows/build.yml

Steps on Android:
1. Unzip this zip
2. Create new GitHub repo, e.g. drone-man-ps4-hello
3. Upload ALL files at root (main.c, Makefile, README.md)
4. On GitHub, create folder .github/workflows and upload build.yml there
   OR if your unzip keeps the folder, upload that folder too
5. Push -> Actions -> check log
6. Download PKG artifact -> USB / /data/pkg -> Install via GoldHEN Package Installer
7. Launch -> white box on dark blue -> CIRCLE to exit -> Delete

Success = installs, shows, exits, deletes, console still fine.
If it fails, copy last 30 lines of red error log.
