# Arcade X OS - project notes for Claude Code

Arcade X ek console-style Linux OS hai (Debian bookworm, live-build). Boot -> PS5-jaisa UI -> Cloud Play (Moonlight/Sunshine) + Games Library (RetroArch, Batocera roms layout).
Name hamesha **Arcade X** rahega.

## Target hardware
Intel HD 5000 (Haswell, VAAPI via i965, H.264 only - HEVC decode nahi), 4-8GB DDR3. Sab kuch halka rakho.

## Layout
- build.sh                      : live-build se arcadex.iso banata hai (sudo ./build.sh, Debian/Ubuntu host par)
- hooks/0100-arcadex.chroot     : user, Moonlight, Tailscale, RetroArch cores, system tuning
- overlay/opt/arcadex/ui/index.html : poora UI (boot animation, profile select, home hero, library, settings, quick menu)
- overlay/opt/arcadex/bridge.py : localhost:8765 HTTP bridge (apps launch, roms scan, cover art, volume, bluetooth, conf)
- overlay/usr/local/bin/arcadex-* : session (cage + chromium kiosk), stream, install, sethost
- overlay/usr/share/plymouth/themes/arcadex : boot splash

## Status: kuch bhi asli hardware/VM par test nahi hua
Pehle ye karo:
1. `sudo ./build.sh` chalao, build errors theek karo (package names, lb config flags).
2. ISO ko QEMU me boot karo: `qemu-system-x86_64 -enable-kvm -m 4096 -cdrom arcadex.iso -vga virtio -display gtk`
   Screenshot lo (QEMU monitor `screendump`) aur UI ki layout/rang check karo. Boot -> profile -> home flow dekho.
3. In cheezon ko khaas verify karo: plymouth splash, cage+chromium start, Moonlight `-platform x11_vaapi` (na chale to `-platform sdl`),
   RetroArch combos (Start+Select = quick menu, Start 2 sec = quit), bluetooth pairing, arcadex-install (sirf VM disk par!).
4. Performance: `free -h`, `systemd-analyze` ka output lo; idle RAM kam se kam rakho.

## Rules
- Koi copyrighted ROM/BIOS/game bundle ya download mat karo. User apni roms `roms/<system>/` me khud rakhta hai.
- arcadex-install disk mita deta hai: sirf VM/test disk par chalao.
- Boot splash aur UI par blur/heavy animation mat daalo (HD 5000).

## Apps + Performance (naya)
- Apps tile: YouTube (chromium + h264-only extension, TV mode), Spotify (google-chrome-stable, Widevine), Discord (chromium web). Controller -> keyboard/mouse: arcadex-padmap (evdev/uinput). Guide button = app band.
- Settings > Performance: arcadex-perf normal|perf|max. Default normal, reboot par normal. Asli CPU overclock nahi (locked multiplier), sirf governor/turbo/GPU boost/RAPL.
- Untested: youtube.com/tv UA, padmap uinput permissions, Widevine in Chrome.
- GeForce NOW: web version (play.geforcenow.com) google-chrome-stable me, padmap passthrough (controller seedha game ko). Native Flatpak app Ubuntu 24.04+ ke liye hai, Debian bookworm par nahi use kiya.
