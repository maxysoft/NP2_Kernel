# NP² Kernel

![NP²_Kernel](https://socialify.git.ci/maxysoft/NP2_Kernel/image?custom_description=Simple+workflow+to+build+ANY+kernel+with+SukiSU-Nova+%2B+SuSFS&description=1&font=Inter&forks=1&issues=1&language=1&name=1&owner=1&pattern=Circuit+Board&pulls=1&stargazers=1&theme=Auto)

Fork of [MiguVT/NP2_Kernel](https://github.com/MiguVT/NP2_Kernel), switched to [SukiSU Nova](https://github.com/SukiSU-Nova/SukiSU-Nova) (formerly SukiSU-Ultra) with KPM support retained.

> [!WARNING]
> **KPM does not work in v3.3.0 (releases #23 and #24).** The SukiSU Ultra v4.3.0 manager showed KPM and version overrides as "unsupported", and `ksud kpm` fails with `os error 95`. Root, SUSFS and modules work. v3.4.0 pins a SukiSU `builtin` that matches the manager and the [SukiSU KernelPatch](https://github.com/SukiSU-Nova/SukiSU_KernelPatch_patch) image. Release #27 is the first v3.4.0 build; KPM works there on a device.
>
> Parts of this fork (workflow changes, scripts, docs) were written with AI assistance. Review the code before use and flash at your own risk.

The [Releases](https://github.com/maxysoft/NP2_Kernel/releases) include builds compatible with the Nothing Phone 2. The following kernels are supported:

- **LineageOS's kernel** - Recommended if you are on a custom rom based on LOS or similar.
- **NothingOSS's kernel** - Recommended if you are on stock or close-to-stock rom.

## Features

- **[SukiSU Nova](https://github.com/SukiSU-Nova/SukiSU-Nova)**: Kernel-level root (KernelSU fork)
- **[SUSFS](https://gitlab.com/simonpunk/susfs4ksu)**: Hide root from banking apps, games, and safety checks
- **[BaseBandGuard](https://github.com/vc-teahouse/Baseband-guard)**: stops root apps and modules from overwriting partitions such as the modem or bootloader by accident. Working since v3.6.5; see [Partition guard](#partition-guard)
- **KPM Support**: KPM modules via [KernelPatch by SukiSU Nova](https://github.com/SukiSU-Nova/SukiSU_KernelPatch_patch). Not working in v3.3.0, see the warning above
- **LZ4 1.10**: newer LZ4 library for zram and erofs, from [arter97's Nothing Phone 2 kernel](https://github.com/arter97/android_kernel_nothing_sm8475). See `SPEC.md` §R
- **TCP BBR**: used by default for uploads since v3.6.5
- **Lazy RCU** (off by default, `rcu_lazy` workflow input): has no effect on this phone, because its bootloader turns it off. See `SPEC.md` §R
- **Linux 5.10.276** (LineageOS build only): upstream LTS fixes from Google's `android12-5.10.276_r00` GKI release, merged onto LineageOS's 5.10.246 kernel. 5.10.276 is the last 5.10 release. See `SPEC.md` §L
- **Crash-log archiver**: keeps the kernel and Android logs of the last 20 boots in `/data/adb/pstore`, so you can read why the phone crashed or rebooted after the next good boot. See [Crash logs](#crash-logs)

## Partition guard

Programs that run with root (root apps, modules and `su` shells) can write directly only to these partitions: `boot`, `init_boot`, `vendor_boot`, `dtbo`, `recovery`, `vbmeta*`, `userdata`, `metadata`, `cache` and `misc`. Flashing a kernel from a root app keeps working. zram also stays writable.

Every other block device is refused with `Operation not permitted`: modem, bootloader, `persist`, `super`, and also SD cards, USB drives and loop devices when a tool writes to the device itself. Files on a mounted partition or USB drive are not affected, and reading (for example for a backup) always works. To write to a refused partition, use fastboot or a zip in recovery. Each refusal is in `dmesg` as `baseband_guard: deny`.

The guard protects against mistakes and careless scripts. It does not stop a malicious program that already has root.

## Install

1. Download the Kernel zip variant you want from [Releases](https://github.com/maxysoft/NP2_Kernel/releases)
2. Boot into recovery (TWRP / OrangeFox)
3. Flash the zip → reboot
4. Install the SukiSU Nova manager APK attached to the same release (`SukiSU_Nova_v3.0.0-mxy_35000-arm64-v8a-release.apk`) to manage root. It is built from the SukiSU Nova v3.0.0 source and signed with this project's key, and the kernel accepts no other manager. Uninstall the official SukiSU Nova app and the old SukiSU Ultra manager first. Superuser grants and modules are kept.

> **Backup your stock boot image first.** Bootloader must be unlocked. Use at your own risk.

### Check a download

Releases from v3.6.6 on are signed by GitHub and cannot be changed after publishing. With the [GitHub CLI](https://cli.github.com/) you can check that a file was built by this repository and is the one from the release:

```bash
gh attestation verify <file> --repo maxysoft/NP2_Kernel
gh release verify-asset <release tag> <file> --repo maxysoft/NP2_Kernel
```

This proves where a file comes from, not that it is free of bugs.

### Installed version

To check the installed version, run `cat /proc/version`. Settings can show an older version when SUSFS uname spoofing is set.

### Built-in Zygisk

The manager APK from v3.6.7 on contains a working built-in Zygisk, so no separate Zygisk module is needed.

1. Uninstall other Zygisk modules such as Zygisk Next, ReZygisk or NeoZygisk. Modules that only use Zygisk, for example LSPosed or Vector, stay.
2. Reboot the phone. A soft reboot is not enough: parts of the old Zygisk keep running and block the new one.
3. Open the SukiSU manager and turn on built-in Zygisk, then reboot again.

To check it, run `adb shell su -c /data/adb/ksud zygisk status`. It must show `"fully_active":true`.

If the phone hangs at "Phone is starting..." after turning it on, run `adb shell su -c /data/adb/ksud zygisk off`, then `adb reboot`.

### Try a build before flashing it

Recovery on the Phone (2) boots the kernel from the `boot` partition, so a kernel that does not boot also breaks recovery. To test a build without writing anything, put the kernel in a copy of your current boot image (for example with `magiskboot`), then run `fastboot boot test-boot.img` from the bootloader. It boots once from RAM; the next reboot uses the flashed kernel again.

### If the phone does not boot

1. Hold Power + Volume down until the bootloader shows.
2. Run `fastboot flash boot boot.img` with the stock `boot.img` of your installed ROM build, or with your backup.
3. Recovery works again. Flash a working kernel zip from there.

### Crash logs

The zip installs a small script, `/data/adb/post-fs-data.d/pstore-archive.sh`. KernelSU runs it as root early in every boot. It copies the previous boot's logs from `/sys/fs/pstore` into a new folder in `/data/adb/pstore/` and keeps the last 20 boots:

- `console-ramoops-0`: kernel log of the previous boot, up to the crash or shutdown
- `pmsg-ramoops-0`: Android log of the previous boot
- `dmesg-ramoops-N`: kernel panic report, only after a panic. The script deletes it from pstore after copying, so each panic is saved once.

Folders are named `boot-<number>-<date>`. The number goes up with every saved boot, so the highest number is the newest. Ignore the date for sorting: it comes from the phone's clock early in boot, before Android sets the time, and often says `1970`. Folders without `boot-` come from zips older than v3.6.4 and are deleted first.

**Setup**

1. Flash the zip from the SukiSU manager, or from a recovery that decrypts `/data`. Without `/data`, the zip prints `crash-log archiver not installed`; flash it again from the manager.
2. In the SukiSU manager, allow root for **Shell**, so `su` works in `adb shell`.
3. Check that the script is there: `adb shell su -c ls /data/adb/post-fs-data.d/`

**After a crash or an unexpected reboot**

1. Boot the phone normally. If the kernel does not boot, flash a working one first (see above). The first good boot saves the logs of the boot that crashed.
2. Open a root shell and list the saved boots, newest first:
   ```sh
   adb shell
   su
   ls -r /data/adb/pstore
   ```
3. Search the newest folder for the cause:
   ```sh
   grep -a -iE 'panic|oops|BUG:|watchdog' /data/adb/pstore/<folder>/console-ramoops-0
   ```
4. To attach the logs to a bug report, copy them all to the PC:
   ```sh
   adb exec-out "su -c 'tar -cf - -C /data/adb pstore'" > pstore.tar
   ```

**Remove it**: `adb shell su -c rm /data/adb/post-fs-data.d/pstore-archive.sh`. Saved logs stay in `/data/adb/pstore` until you delete that folder.

A kernel that dies before pstore starts, as release #22 did, leaves no log. Test new builds with `fastboot boot` first (see above).

## Build it yourself

1. Fork this repo
2. Go to **Actions** → **Build NP2 Kernel** → **Run workflow**
3. Download the zip from the completed run

The workflow can build any GKI-based kernel — fork it for your own device/kernel. Custom patches are supported: put them in a `patches/your_device` folder and pass it to the workflow input.

## Credits

- [MiguVT](https://github.com/MiguVT/NP2_Kernel) - Original NP2_Kernel workflow this fork is based on
- [SukiSU Nova maintainers & contributors](https://github.com/SukiSU-Nova/SukiSU-Nova) - SukiSU Nova (formerly SukiSU-Ultra)
- [simonpunk](https://gitlab.com/simonpunk/susfs4ksu) - SUSFS
- [osm0sis](https://github.com/osm0sis/AnyKernel3) - AnyKernel3
- [vc-teahouse & contributors](https://github.com/vc-teahouse/Baseband-guard) - BaseBandGuard
