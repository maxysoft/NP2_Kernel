# Changelog
> Updates not listed here are because there wasn't changes on the workflow, only updated upstream.

## v3.6.7 - Working built-in Zygisk (Jan.01 2027)

The kernel is the same as in v3.6.6. Only the manager APK changed.

### Fixed
- "Built-in Zygisk" in the SukiSU manager did not start, and the option turned itself off after a few seconds. Our manager APK was built without the Zygisk files. They are now built from source and included.
- Turning it on in a running system did not load its SELinux rules, so it would still have failed until a reboot.
- With built-in Zygisk on, the phone hung at "Phone is starting..." when a module adds files to `/product/overlay`, as the Vanadium WebView module does. Zygisk hid these files from a system process that still needed them, so no app could start.
- A Zygisk module that crashes Android at every start no longer causes an endless boot loop: after 5 quick restarts Zygisk stays off until the next reboot. Safe mode now turns built-in Zygisk off for that boot too.
- A module that needs a newer Zygisk version is skipped instead of crashing every app.
- The Zygisk daemon runs helper libraries as root only from installed modules.
- The manager's version name is now `3.0.0-mxy` instead of `v3.0.0-mxy`. Screens that add their own "v" showed it twice.
- Install the APK from this release over the old one. It has the same version number (35000), so the manager does not offer it as an update. See "Built-in Zygisk" in the README.

## v3.6.6 - No shutdown timeout with app modules, signed releases (Dec.28 2026)

### Added
- Releases are signed: GitHub records which commit and workflow built the kernel zip and the manager APK. Published releases can no longer be changed. See "Check a download" in the README.
- The file name of the kernel zip and the release title contain the version.

### Fixed
- `/data` still could not be unmounted at shutdown or reboot when a module mounts a patched app over an installed one, as Morphe does. SUSFS hid that mount from Android's `init`, which has to remove it first. `init` now sees it; apps, `adb shell` and zygote still do not. As in v3.6.5, files that modules mount over `/system` keep the file system open until the reboot; Android writes everything to storage before that.

## v3.6.5 - Fixes from a full kernel check (Dec.27 2026)

Test build without a release.

### Fixed
- The partition guard (Baseband-guard) did nothing. It looked for the root names of KernelSU's `su` and Magisk, but SukiSU uses another one. Root apps, modules and `su` shells can now write directly only to `boot`, `vendor_boot`, `dtbo`, `recovery`, `vbmeta*` and a few more; the modem, bootloader and all other partitions are refused, and so are USB drives and loop devices when a tool writes to the device itself. See "Partition guard" in the README.
- The guard could crash the phone, or freeze a program for good, when a symbolic link was renamed.
- Using `su` in a terminal damaged an internal object that all programs share. A program that then opened such an object through `/proc` could crash the phone.
- `/data` could not be unmounted at shutdown or reboot, because a file watcher held it. Android then waited, killed every process and tried again in vain. Files that modules mount over `/system` still keep its file system open until the reboot; Android writes everything to storage before that, as it did until now.
- The root log now shows which file was started through `su` and which app did it. The name was always empty and the user id always 0.
- TCP BBR was announced but never built in. It is now included and used by default.
- The CPU spoof extension no longer shortens the kernel's short delays or overwrites a neighbouring variable. It no longer changes the BogoMIPS value.

### Changed
- Listing a directory no longer costs an extra lookup per file for programs that see every file anyway.
- Lazy RCU is off by default. It never had an effect on this phone, because the bootloader passes `rcupdate.rcu_expedited=1`.

## v3.6.4 - Crash-log archiver fix (Dec.27 2026)

Same kernel source as v3.6.3, which was a test build without a release.

### Fixed
- The crash-log archiver deleted each new log at once when 20 were already saved, panic reports included. The phone's clock says 1970 early in boot, so the newest log looked like the oldest. Folders in `/data/adb/pstore` now carry a boot number, for example `boot-00012-19700110-021405`, and the highest number is the newest.
- To get the new script, flash the zip from the SukiSU manager, or from a recovery that decrypts `/data`.

## v3.6.3 - Linux 5.10.276, SELinux hide and memory leak fixes (Dec.27 2026)

### Changed
- Kernel updated from 5.10.275 to 5.10.276, Google's `android12-5.10.276_r00` GKI release (`d5c0b800f887`, KMI generation 9). It is a qualified release again, not a branch head as in v3.6.2. The kernel ABI (KMI) is unchanged, so the ROM's vendor modules load as before. 52 CVEs are fixed in built-in code; see `docs/cve-5.10.276.md`.
- 5.10.276 is the last 5.10 release: kernel.org ended 5.10 support on Dec.1 2026. Later fixes arrive only if Google adds them to its Android kernel.
- SukiSU `builtin` (`4bec532d`), SUSFS v2.4.0 (`1bea9e8f`) and the manager (v3.0.0-mxy, 35000) stay as they are. Newer SUSFS commits need a SukiSU branch this kernel does not use; with them, hidden paths would show up again for every app.
- The manager APK is built with Rust 1.101.0 and keeps its version, so the update check does not offer it.
- `softprops/action-gh-release` updated to v3.1.1, `gradle/actions` to v6.5.0.
- LZ4 stays at 1.10. Version 1.12.0 (Dec.25 2026) was checked: no fix that this kernel needs and no speed gain for zram were found.

### Fixed
- SUSFS SELinux hide could treat a normal SELinux type as hidden, and could refuse to hide a second type, when two types fell into the same hash bucket. It now compares the type itself. SUSFS reports crashes from this bug on some devices; none was seen on this phone.
- The kernel leaked one credential object every time a program started (three SukiSU checks took a reference and never dropped it), so kernel memory use grew slowly with uptime.

## v3.6.2 - Linux 5.10.275 and an erofs fix (Nov.28 2026)

### Changed
- Kernel updated from 5.10.270 to 5.10.275, taken from Google's `android12-5.10-lts` branch, which already contains the `android12-5.10.272_r00` release. Google has no GKI release tag for 5.10.275 yet. The kernel ABI (KMI) is unchanged, so the ROM's vendor modules load as before. 273 CVEs are fixed in built-in code; see `docs/cve-5.10.275.md`.
- AnyKernel3 updated to `41f04bdb`. Its `magiskboot` and `magiskpolicy` are the ones from the stable Magisk v31.1 release.
- `softprops/action-gh-release` updated to v3.0.4.
- LZ4 stays at 1.10. Version 1.11.1 was ported and tested, but it showed no gain and needs an upstream fix that is not released yet.

### Fixed
- erofs partitions (`/vendor`, `/odm`, `/vendor_dlkm`) could, in rare cases, read corrupted data when LZ4 decompressed in place. The safety margin was one byte too small for the LZ4 1.10 decoder, shipped since release #21. The margin is now correct, and the build fails if it goes missing.

## v3.6.1 - SukiSU kernel fixes (Nov.27 2026)

### Fixed
- The manager's "su compat" switch now works. With SUSFS, the kernel checked a flag the switch never changed. The same mix-up let the kernel write 8 bytes past that flag's end at boot. Turning it off hides `/system/bin/su` only; the KernelSU boot hooks keep running.
- Restricted app profiles get `CAP_DAC_READ_SEARCH` before running `ksud`, as intended. Before, a typo gave them `CAP_DAC_OVERRIDE` instead.
- Switching SELinux hide off during boot could free its policy copy while the kernel was still reading it. The copy is now kept once hide has run.

### Security
- When the manager package is uninstalled, the kernel always drops its manager rights. Before, an app that got the same uid in the same package update would keep them.
- `extra_patches_dir` must point inside the repository checkout.

## v3.6.0 - Own SukiSU Nova manager build (Nov.27 2026)

### Changed
- **Own manager build.** Each release now carries `SukiSU_Nova_v3.0.0-mxy_35000-arm64-v8a-release.apk` and its sha256. CI builds it from the SukiSU Nova v3.0.0 source and signs it with this project's key. Install exactly this APK.
- **The kernel accepts only that key.** The official SukiSU Nova APK no longer works with this kernel. Uninstall it, then install the APK from the release: Android does not install an app over one signed with another key. Superuser grants are kept: the kernel stores them in `/data/adb/ksu/.allowlist`, not in the app. Modules stay in `/data/adb/modules`. The app's own settings, such as theme and appearance, are lost with the uninstall.
- The manager's update check reads this project's releases instead of SukiSU Nova's. It only offers an APK whose link points to this project's releases.
- A manager rebuilt with only this project's changes keeps version code 35000, so the update check does not offer it: install the APK from the newer release over the installed one.
- The Theme Store is removed from the manager. Local themes and colour settings still work.
- `kptools` and `kpimg` inside the manager come from a fixed SukiSU_patch commit, checked by sha256. The `kpimg` is the same file the kernel build uses.

### Security
- Module WebUI pages can no longer load anything from the internet. Before, a link, form or frame could load a remote site inside the module page, where it could call the root interface (`ksu.exec`). Links to other sites open in the browser. Modules whose page needs online fonts, scripts or APIs stop working partly or fully.
- The manager is signed in a separate CI job after the build, so the signing key never reaches the Gradle build or its downloaded dependencies. The APK carries only a v2 signature, the only kind the kernel accepts.
- The kernel's list of trusted manager keys has one entry instead of 7 fork keys.

## v3.5.0 - SukiSU Nova manager v3.0.0 (Nov.27 2026)

### Changed
- **SukiSU Nova manager v3.0.0.** SukiSU-Ultra was renamed to SukiSU Nova. Install `SukiSU_Nova_v3.0.0_35000-arm64-v8a-release.apk` from the [v3.0.0 release](https://github.com/SukiSU-Nova/SukiSU-Nova/releases/tag/v3.0.0). It is a separate app (`com.sukisu.nova`). The old SukiSU Ultra manager does not work with this kernel: uninstall it.
- SukiSU `builtin` at `4bec532d`, up from `1cfa5734`. 12 commits: SELinux generation tracking and `selinux_hide` fixes ported from KernelSU, the `KSU_SUSFS_PRIORITY_UID_FILTER` Kconfig option, the rename to Nova.
- SUSFS v2.4.0 at `1bea9e8f` (Nov.9 2026), up from `487cbbb5`: rate-limited logging of hidden SELinux types and rules, `O_NOATIME` when the priority uid filter reads its file, and the priority uid filter is now its own Kconfig option (`CONFIG_KSU_SUSFS_PRIORITY_UID_FILTER`, on, checked by the build). Not the branch head: its new `sus_path_uid_filter` needs a newer SukiSU branch.
- Zip and release names say `SukiSU-Nova`.
- Builds with `susfs_support` off now stop with an error. With SUSFS off, SukiSU builds in a prebuilt binary (`runner_xxd.h`) that runs at boot as part of init and cannot be checked against source. With SUSFS on, that runner is built from source.

### Fixed
- The CI manager check failed because the old SukiSU-Ultra releases are gone. It now reads the SukiSU Nova releases.
- URLs moved off the `SukiSU-Ultra` GitHub org. Its name was re-registered by an unknown party. This covers the `setup.sh` fetch and the `kpimg`/`kptools` download. The sha256 pins are unchanged.

### Security
- `KSU_GITHUB_VER=3.0.0` is set in the build. Without it, SukiSU's `kernel/Makefile` took the latest GitHub release tag name and put it, unchecked, into the compiler command line. A crafted tag name could run commands on the CI runner. CI now fails if the value does not match the pinned manager.
- SukiSU's signature fallback is removed from the build. With no `com.sukisu.nova` manager installed, it made any app signed with one of 7 built-in fork keys the root manager, whatever its package name. CI deletes the `ksu_sig_fallback_init()` call and fails if it is still there.
- Workflow inputs no longer go straight into shell scripts. `build.yml` passes them through `env:`, so a crafted input value cannot run commands on the CI runner.

## v3.4.0 - SukiSU-Ultra manager v4.3.0-r1 (Nov.5 2026)

### Fixed
- **KPM did not work in v3.3.0.** In release #23, `ksud kpm` failed with `os error 95`, and the manager showed KPM and version overrides as "unsupported". SukiSU-Ultra `builtin` `6397fcb5` was older than the extension interface the v4.3 manager uses, and its KPM bridge (ABI 1) did not match the 0.14.0 `kpimg`, which is built from a newer KernelPatch commit with ABI 2. `builtin` now has both. The build now checks for ABI 2.

### Changed
- **SukiSU-Ultra manager v4.3.0-r1.** Install `SukiSU_v4.3.0-r1_41140-release.apk`. Its uapi version is still 6, so v4.3.0 also works.
- SukiSU-Ultra `builtin` at `1cfa5734` (Nov.1 2026), up from `6397fcb5`. New: the KPM page and version overrides in the manager, KPM modules loaded at post-fs-data, the SELinux-hide policy parsing fix (#3936), balanced file references when wrapped files are reopened (tiann/KernelSU#3958), a mount_hide crash fix, and no console logging from atomic paths.
- SUSFS v2.3.0 at `487cbbb5` (Nov.2 2026), up from `cfa82d53`: a reworked SELinux-hide that uses the safer hash with full tuple comparison, and a reworked uid parser for the priority uid filter. SukiSU now renews the filter again after it rescans installed apps, so new apps are filtered at once. SUSFS's newest commits are not used: they build the priority uid filter only under a config option SukiSU does not have yet, and the kernel would not link.
- KPM modules load through SukiSU's KernelPatch bridge, ABI 2, with the same `kptools-linux` and `kpimg` 0.14.0 files as v3.3.0.
- **ThinLTO instead of full LTO.** The full-LTO link ran out of memory on the 16 GB GitHub runner and killed both builds of this version. ThinLTO links in parallel and needs less memory. CFI stays on.

### Notes
- The build checks the driver against manager v4.3.0-r1, not the latest SukiSU release. It warns when a newer manager is out.

## v3.3.0 - Linux 5.10.270 (Oct.30 2026)

Releases #22 (does not boot), #23 and #24 (built without KPM).

### Fixed
- **Release #22 did not boot.** The phone went straight to Qualcomm CrashDump Mode, and recovery crashed too. Cause: `patch_linux` 0.14.0 embeds a 16-byte stub instead of the KernelPatch image, and it pointed the kernel's first instruction past the end of `Image`. From #23 on, KPM is patched with `kptools-linux` and the `kpimg` from the same 0.14.0 release, and the build fails unless `kptools-linux -l` shows a patched image with kpimg `0xe00`.

### New
- **Crash logs are kept.** Flashing the zip installs `pstore-archive.sh` as a KernelSU `post-fs-data.d` script (from recovery only when `/data` is decrypted). At every boot it copies the previous boot's logs from `/sys/fs/pstore` into a new folder in `/data/adb/pstore/` and keeps the last 20 boots. See the README.
- **LineageOS kernel updated from 5.10.269 to 5.10.270.** The LineageOS build now applies Google's `android12-5.10.270_r00` GKI release (`a5829f70a566`, KMI generation 9) on top of LineageOS's `lineage-23.2` kernel. The NothingOSS build is not affected.
- 80 published CVEs in code built into the kernel are fixed compared with 5.10.269. The list, with the ones still open, is in [docs/cve-5.10.270.md](docs/cve-5.10.270.md). Examples:
  - CVE-2026-89783: xfrm6: fix out-of-bounds write in xfrm6_input_addr() when secpath is full
  - CVE-2026-53078: bpf: Fix same-register dst/src OOB read and pointer leak in sock_ops
  - CVE-2025-40123: bpf: Enforce expected_attach_type for tailcall compatibility
  - CVE-2026-89569: Bluetooth: RFCOMM: serialize security confirmation handling
  - CVE-2026-80912: selinux: reject an unclaimed class value in security_get_classes()
  - CVE-2026-81008: interconnect: Fix use after free in icc_get() and of_icc_get_by_index()
  - CVE-2026-89736: usb: gadget: u_audio: Fix use-after-free on sound card disconnect
  - CVE-2026-89726: lib/ucs2_string.c: fix out-of-bounds read in ucs2_strnlen()

### Changed
- `patches/lineage-lts/0001-android12-5.10.270_r00.patch` replaces the 5.10.269 patch. It is the 5.10.269 merge plus a merge of `android12-5.10.270_r00`: 833 commits, with stable 5.10.270, some 5.10.271 fixes that ACK merged early, and the Android-specific commits listed below.
  - None of the 7,315 KMI symbols is removed or changes its CRC, so the ROM's vendor modules keep loading. 20 other exports change their CRC (Bluetooth L2CAP and `hci_conn_*`, `crypto_ecdh_*`); none is used by the in-tree modules.
  - Conflicts in 2 Qualcomm driver files, both built as modules: `drivers/dma/qcom/bam_dma.c` keeps LineageOS's teardown and adds the autosuspend cleanup; `drivers/rpmsg/qcom_glink_native.c` takes upstream's rpmsg device removal helper. LineageOS's code already had upstream's deadlock fix.
- **SukiSU-Ultra manager v4.3.0.** Install `SukiSU_v4.3.0_41100-release.apk`. SukiSU's SUSFS-capable `builtin` branch now has the same uapi version as v4.3.0 (6), so the manager runs fully featured: Superuser and Module tabs, ksud install. Manager v4.2.0 no longer matches this kernel.
- SukiSU-Ultra `builtin` at `6397fcb5` (Oct.25 2026).
- SUSFS v2.3.0 at `cfa82d53`: adds the priority uid filter and more SELinux-hide fixes. SukiSU updates the filter before it rescans installed apps, so an app installed since the last package change is added one change late.
- KPM: `kptools-linux` and `kpimg` from SukiSU_KernelPatch_patch 0.14.0.

### Notes
- KPM does not work in this version (`os error 95`). Fixed in v3.4.0.
- The build checks the driver against manager v4.3.0, not the latest SukiSU release. It warns when a newer manager is out.
- ACK reverted 3 fixes from 5.10.270 in code built into the kernel because they change the KMI: CVE-2025-38097 (espintcp), CVE-2026-43198 (`tcp_v6_syn_recv_sock()` race), CVE-2026-90329 (HID probe cleanup). They stay open.
- 85 CVEs fixed upstream after 5.10.270 affect code built into this kernel and are still open.
- The 5.10.269 CVE list's "no 5.10 fix" count (57) was wrong: it counted bugs introduced after 5.10. The corrected count for 5.10.270 is 703. It includes some CVEs that do not apply to 5.10, because records with an unknown origin mark every kernel as affected.

<details>
<summary>Android-specific commits in android12-5.10.270_r00 (19)</summary>

- `a5829f70a566` Revert "Bluetooth: btusb: Fix BD_ADDR byte order in btusb_set_bdaddr_wcn6855()"
- `a6db604157a1` UPSTREAM: clk: at91: pmc: #undef field_{get,prep}() before definition
- `9486312bd943` Revert "of: property: use unsigned int return on of_graph_get_endpoint_count()"
- `f19a7b8cc968` Revert "HID: split apart hid_device_probe to make logic more apparent"
- `fafc9a78fb5e` Revert "HID: ensure timely release of driver-allocated resources"
- `22257cb249aa` Revert "HID: synchronize input before cleaning up a failed probe"
- `40995b951777` Revert "fanotify: report full event length for FIONREAD"
- `a4c9cdd49861` Revert "power: supply: sc2731_charger: Convert to platform remove callback returning void"
- `15468f2e0d11` Revert "power: supply: sc2731_charger: cancel work on remove"
- `d83b86f26806` Revert "espintcp: remove encap socket caching to avoid reference leak"
- `764ca2894abc` Revert "tcp: fix potential race in tcp_v6_syn_recv_sock()"
- `263b10a805c6` BACKPORT: UPSTREAM: f2fs: compress: fix UAF of f2fs_inode_info in f2fs_free_dic
- `e0b656e8a493` BACKPORT: UPSTREAM: f2fs: compress: change the first parameter of page_array_{alloc,free} to sbi
- `2008f7c55f74` UPSTREAM: Bluetooth: SCO: Fix use-after-free in sco_recv_frame() due to missing sock_hold
- `029cea2997d4` UPSTREAM: Bluetooth: SCO: Fix UAF on sco_sock_timeout
- `7b7d813beaff` UPSTREAM: Bluetooth: L2CAP: Fix UAF in channel timeout by holding conn ref
- `41f594ae654b` Revert "irqchip/mbigen: Fix mbigen node address layout"
- `8b998c171ed8` Revert "media: v4l2-dev: fix error handling in __video_register_device()"
- `2a6663b4fdcf` Revert "USB: serial: keyspan_pda: fix information leak"

</details>

## v3.2.0 - LZ4 1.10 and lazy RCU (Oct.14 2026)

### New
- **LZ4 1.10.0.** zram swap and the erofs `/vendor` partitions use the kernel's LZ4 library, now LZ4 v1.10.0 instead of 1.8.3, as adapted by arter97 for the Nothing Phone 2. arter97 measured 3.8% faster zram. Both the LineageOS and NothingOSS builds get it.
- **Lazy RCU, on by default.** The kernel batches deferred memory frees for up to 10 seconds instead of waking an idle CPU for each one, to save power when the phone is idle. Code that waits for those frees (SCSI/UFS error handling, networking, workqueues, per-CPU reference counts) still gets them right away. Run the workflow with `rcu_lazy` off to build without it.

### Notes
- f2fs LZ4HC compression levels 10 and above now compress like level 9, which avoids a kernel stack overflow. Levels 13–16 are still accepted as mount options. The phone's default setup does not use f2fs compression.
- Neither change touches the vendor module interface, so the ROM's modules keep loading.
- If the phone stalls after suspend, Wi-Fi changes or app switches, rebuild with `rcu_lazy` off and report it.

## v3.1.0 - Linux 5.10.269 (Oct.13 2026)

### New
- **LineageOS kernel updated from 5.10.246 to 5.10.269.** The LineageOS build now applies Google's `android12-5.10.269_r00` GKI release on top of LineageOS's `lineage-23.2` kernel. That brings in the upstream stable releases 5.10.247 to 5.10.269 and keeps the vendor module ABI (KMI) unchanged. The NothingOSS build is not affected.
- 542 published CVEs in code built into the kernel are fixed compared with 5.10.246. The full list, with the ones still open, is in [docs/cve-5.10.269.md](docs/cve-5.10.269.md). Examples:
  - CVE-2025-40280: tipc: Fix use-after-free in tipc_mon_reinit_self().
  - CVE-2025-39866: fs: writeback: fix use-after-free in __mark_inode_dirty()
  - CVE-2025-38129: page_pool: Fix use-after-free in page_pool_recycle_in_ring
  - CVE-2026-23458: netfilter: ctnetlink: fix use-after-free in ctnetlink_dump_exp_ct()
  - CVE-2025-40083: net/sched: sch_qfq: Fix null-deref in agg_dequeue
  - CVE-2026-23204: net/sched: cls_u32: use skb_header_pointer_careful()
  - CVE-2025-40215: xfrm: delete x->tunnel as we delete x
  - CVE-2025-38591: bpf: Reject narrower access to pointer ctx fields
  - CVE-2025-21863: io_uring: prevent opcode speculation

### Kernel patches applied (LineageOS build, in order)
1. **`patches/lineage-lts/0001-android12-5.10.269_r00.patch`**: a merge of ACK GKI tag `android12-5.10.269_r00` (`47f3be4bebff`, KMI generation 9) into LineageOS `lineage-23.2` at `4ec5491f6b5f`.
   - 4,423 commits touching 3,222 files: 23 stable releases (5.10.247 to 5.10.269) plus Android-specific commits, listed below without the ABI-file updates.
   - None of the 7,313 KMI symbols is removed or changes its CRC, so the ROM's vendor modules keep loading.
   - The build stops if LineageOS's branch has moved since the patch was made, instead of applying it with fuzz.
   - Conflicts in 13 files. LineageOS keeps its Qualcomm (CLO) driver code, and each LTS fix is ported only where the fixed code exists:
     - `fs/file.c`: LineageOS's version, which already has the `close_range` fixes.
     - `scripts/Kbuild.include`: LineageOS's version; `gcc-min-version` and `clang-min-version` added to `scripts/Makefile.compiler`.
     - `net/qrtr/af_qrtr.c`: tx-flow table moved to xarray (memory leak fix), `qrtr_port_remove` refcount fix, packet size check, sockets limited to the initial network namespace.
     - `net/qrtr/ns.c`: `remove()` use-after-free fix, limits of 128 lookups, 512 nodes and 256 servers per node, node freed on BYE.
     - `drivers/slimbus/qcom-ngd-ctrl.c`: interrupt enabled only after the controller is registered.
     - `drivers/mmc/host/sdhci-msm.c`: SDR50 tuning clears the previous mode bits.
     - `drivers/remoteproc/qcom_sysmon.c`: `subsys_name_len` widened to `u32`.
     - `drivers/bus/mhi/host/main.c`, `drivers/rpmsg/qcom_glink_native.c`: LineageOS's version, which already has an equivalent fix.
     - Documentation and other-architecture files: no effect on the build.
   - Extra fix on top of the merge: `net/qrtr/ns.c` frees nodes and servers with `kfree_rcu`, and the lockless `qrtr_get_service_id()` reader runs under `rcu_read_lock()`. Without it, the ported node free could cause a use-after-free when a remote processor such as the modem restarts.
2. **SukiSU-Ultra** `builtin` branch at `6c284e95`, installed by its `setup.sh`. Driver version 40900, matching manager v4.2.0.
3. **SUSFS v2.3.0** at `14c45388`: `50_add_susfs_in_gki-android13-5.10.patch` plus `fs/susfs.c` and its headers.
4. **Baseband-guard v1.1** at `d4f73021`, added to `CONFIG_LSM`.
5. **KPM**: `patch_linux` from SukiSU_KernelPatch_patch 0.13.0 patches the built `Image`. Its sha256 is now checked.
6. Optional, off by default: **Droidspaces-OSS** kABI patches (`droidspaces_support`).

<details>
<summary>Android-specific commits in android12-5.10.269_r00 (86)</summary>

- `68b594c57e2c` BACKPORT: leds: spi-byte: Use devm_led_classdev_register_ext()
- `8f6bc5d191ab` FROMLIST: KVM: arm64: sys_regs: disable -Wuninitialized-const-pointer warning
- `565d0d988289` UPSTREAM: fs, close_range: add flag CLOSE_RANGE_CLOEXEC
- `a29a6fc8d207` UPSTREAM: close_range: unshare all fds for CLOSE_RANGE_UNSHARE | CLOSE_RANGE_CLOEXEC
- `ee498814339c` UPSTREAM: file: fix close_range() for unshare+cloexec
- `0eea01897f7e` ANDROID: GKI: x86 Enable SafeSetID to limit CAP_SET{U/G}ID capabilities
- `f214164d7105` ANDROID: GKI: arm64 Enable SafeSetID to limit CAP_SET{U/G}ID capabilities
- `c2c71b6100d3` UPSTREAM: xfrm: delete x->tunnel as we delete x
- `4a18e4a82f89` ANDROID: GKI: fix crc build error in blk-mq.c
- `6d1c9abb5090` BACKPORT: staging: rtl8712: Remove driver using deprecated API wext
- `31414b7c10fe` BACKPORT: PM: hibernate: Rename lzo* to make it generic
- `ed0ff7c4b809` BACKPORT: PM: hibernate: Move to crypto APIs for LZO compression
- `a7cad8e2affa` UPSTREAM: PM: hibernate: Add support for LZ4 compression for hibernation
- `c0d1d89e4865` BACKPORT: PM: hibernate: Support to select compression algorithm
- `4e4a921d9a3d` ANDROID: GKI: remove fbcon.c.orig and fbcon.c.rej
- `065f21cdf8a0` FROMGIT: mm/tracing: rss_stat: ensure curr is false from kthread context
- `7257ab4c887d` ANDROID: uid_sys_stat: split the global lock uid_lock to the fine-grained locks for each hlist in hash_table.
- `c1dae9ca378e` ANDROID: uid_sys_stat: instead update_io_stats_uid_locked to update_io_stats_uid
- `51f6f1e4a24e` ANDROID: uid_sys_stats: Drop CONFIG_UID_SYS_STATS_DEBUG logic
- `608d2727a50e` ANDROID: uid_sys_stats: Fully initialize uid_entry_tmp value
- `5a51bc77aad9` ANDROID: uid_sys_stat: fix data-error of cputime and io
- `450981d6f654` ANDROID: uid_sys_stat: simplify code structure
- `2fa386e94ce0` UPSTREAM: HID: playstation: Center initial joystick axes to prevent spurious events
- `43d0a3cb4ae2` FROMGIT: HID: logitech-hidpp: Prevent use-after-free on force feedback initialisation failure
- `a2c0afcf709b` ANDROID: 16K: improve robustness of vma padding logic
- `74f674a82a4f` ANDROID: 16K: skip fault-around in ELF segment padding holes
- `f7638318f68a` BACKPORT: erofs: fix lz4 inplace decompression
- `1099434f8919` FROMGIT: HID: logitech-dj: Standardise hid_report_enum variable nomenclature
- `2c537e6fa26a` FROMGIT: HID: logitech-dj: Prevent REPORT_ID_DJ_SHORT related user initiated OOB write
- `f6a5f7c61991` FROMGIT: HID: logitech-dj: fix wrong detection of bad DJ_SHORT output report
- `3cec2fea17cb` ANDROID: f2fs: Fix the incorrect jump label in f2fs_remount
- `e179ca540e63` ANDROID: 16K: Allow VMAs with all padding pages.
- `720a9bbecc36` UPSTREAM: tipc: fix double-free in tipc_buf_append()
- `505222d3a241` UPSTREAM: nfc: llcp: add missing return after LLCP_CLOSED checks
- `abd6522f2e8c` BACKPORT: PM: sleep: Restore asynchronous device resume optimization
- `d37e9631e30c` ANDROID: 16K: Fix padding calculation during VMA split
- `cce213662e6a` FROMGIT: can: bcm: prevent thrtimer UAF in rx path by checking RX_NO_AUTOTIMER
- `469bc6c1dfe9` FROMGIT: nfc: llcp: Fix use-after-free in llcp_sock_release()
- `6841920a893b` FROMGIT: nfc: llcp: Fix use-after-free race in nfc_llcp_recv_cc()
- `476372166ef9` ANDROID: GKI: preserve the kernel API for struct task_struct
- `0114bfac0bb4` UPSTREAM: xfrm: esp: avoid in-place decrypt on shared skb frags
- `6f1e24a4394a` BACKPORT: UPSTREAM: ALSA: usb-audio: Evaluate packsize caps at the right place
- `49bad5450dde` UPSTREAM: net: skbuff: preserve shared-frag marker during coalescing
- `cc0cd5933978` UPSTREAM: net: skbuff: propagate shared-frag marker through frag-transfer helpers
- `d1d84dad44dd` UPSTREAM: HID: wacom: Fix OOB write in wacom_hid_set_device_mode()
- `cb6514bc6551` BACKPORT: l2tp: improve tunnel/session refcount helpers
- `9aad1ce7d561` ANDROID: Add back l2tp_{session,tunnel}_{inc,dec}_refcount() for the ABI
- `3110f3baea9d` UPSTREAM: l2tp: pppol2tp: hold reference to session in pppol2tp_ioctl()
- `4a60eec36365` ANDROID: GKI: fix up task_struct abi .xml issue
- `85b96627f31c` BACKPORT: f2fs: fix to update i_ctime in __f2fs_setxattr()
- `c051dba3113d` BACKPORT: f2fs: remove unneeded check condition in __f2fs_setxattr()
- `4d0348acdabd` BACKPORT: f2fs: reduce expensive checkpoint trigger frequency
- `c6284a493b89` UPSTREAM: Bluetooth: RFCOMM: hold listener socket in rfcomm_connect_ind()
- `dc589d3123e3` UPSTREAM: ipv6: rpl: reserve mac_len headroom when recompressed SRH grows
- `a00af2707c1d` ANDROID: dm-bow: Fix Use-After-free in dm_bow_dtr()
- `85c6f4de1d52` UPSTREAM: HID: core: Add printk_ratelimited variants to hid_warn() etc
- `b15385fb9e7b` UPSTREAM: HID: pass the buffer size to hid_report_raw_event
- `59306b4171e0` UPSTREAM: HID: core: Fix size_t specifier in hid_report_raw_event()
- `66148b715004` ANDROID: Fix ABI issues related to changed hid_report_raw_event()
- `751bf3be5ffa` UPSTREAM: KVM: arm64: Remove VPIPT I-cache handling
- `73e826dacb2b` UPSTREAM: arm64: tlb: Allow XZR argument to TLBI ops
- `9ddbab5ce264` UPSTREAM: arm64: tlb: Optimize ARM64_WORKAROUND_REPEAT_TLBI
- `1d82784d6b21` UPSTREAM: arm64: cputype: Add NVIDIA Olympus definitions
- `ce1537d8895b` UPSTREAM: arm64: cputype: Add C1-Ultra definitions
- `ab7249554b41` UPSTREAM: arm64: cputype: Add C1-Premium definitions
- `f48c3363e451` FROMGIT: HID: core: Fix OOB read in hid_get_report for numbered reports
- `fde2bc4436a3` UPSTREAM: arm64: errata: Mitigate TLBI errata on various Arm CPUs
- `607992033728` UPSTREAM: arm64: errata: Mitigate TLBI errata on NVIDIA Olympus CPU
- `55015cbebc73` UPSTREAM: arm64: Subscribe Microsoft Azure Cobalt 100 to ARM Neoverse N2 errata
- `abe35a8d1cc4` UPSTREAM: arm64: errata: Mitigate TLBI errata on Microsoft Azure Cobalt 100 CPU
- `e28e661de11e` BACKPORT: UPSTREAM: rtmutex: Use waiter::task instead of current in remove_waiter()
- `bf430f0bd02b` BACKPORT: locking/rtmutex: Skip remove_waiter() when waiter is not enqueued
- `cf3477150a7e` BACKPORT: FROMGIT: dma-coherent: use KiB in DMA allocation logs
- `d5be58b56294` BACKPORT: rcu: Move expedited grace period (GP) work to RT kthread_worker
- `d1b86d32f34a` UPSTREAM: binder: fix UAF in binder_thread_release()
- `1290154c4865` UPSTREAM: binder: fix UAF in binder_free_transaction()
- `1d929bc65095` ANDROID: netfilter: xt_quota2: fix UAF in q2_get_counter error path
- `d44af2f37dae` UPSTREAM: net: ethernet: rmnet: Always subtract MAP header
- `fb7335c9f16f` UPSTREAM: ipv6: mcast: use rcu-safe version of ipv6_get_lladdr()
- `31091ad0d592` UPSTREAM: mld: fix suspicious RCU usage in __ipv6_dev_mc_dec()
- `a3948769f133` UPSTREAM: selinux: enable genfscon labeling for securityfs
- `c7ef97b4cbd2` ANDROID: memcg: add vendor hook to skip psi recording on allocation throttling
- `e165496edc11` ANDROID: do not account memcg limiting as global PSI stall
- `ba4a1987b285` ANDROID: GKI: update abi changes due to fscrypt_master_key abi changes
- `88d17c60ed92` UPSTREAM: nfc: llcp: bound the connect_sn TLV walk to the skb
- `b5ed64651ffc` UPSTREAM: HID: magicmouse: Prevent out-of-bounds (OOB) read during DOUBLE_REPORT_ID

</details>

### Security
- The build job now runs with a read-only GitHub token. Releases are published from a separate job that runs no build code.
- The checkout no longer leaves the GitHub token on disk, and the unused `actions: write` permission is gone.
- `patch_linux` must match a pinned sha256, because its release tag can be moved.
- Runs of `build-all.yml` no longer publish releases.

### Fixed (since v3.0.4)
- SUSFS was never compiled in: `CONFIG_KSU_SUSFS` was silently dropped while the release notes said `SUSFS: true`. It now comes from SukiSU's `builtin` branch, and the build fails if a requested feature is missing from the kernel config.
- "manager version and kernelsu driver version mismatch": the driver version is pinned to the manager's, and the build checks it against the latest stable SukiSU-Ultra manager.
- Flashing with current AnyKernel3.
- ccache now works; zip names carry the build date.

### Changed (since v3.0.4)
- ReSukiSU replaced by SukiSU-Ultra. Install the manager version named in the release notes.
- Every third-party source is pinned to an exact commit.
- Optional Droidspaces-OSS container support (off by default).

### Known limitations
- Only the kernel `Image` is replaced. The ROM's vendor modules stay at 5.10.246, so fixes in drivers built as modules (27 CVEs, and the qrtr, slimbus, sdhci-msm and sysmon changes above) do not reach the phone.
- 130 CVEs fixed upstream in 5.10.270 and 5.10.271 affect code built into this kernel and are still open, and 57 more have no 5.10 fix yet. They will come with the next ACK `android12-5.10` GKI release.
- If Settings still shows 5.10.246, SUSFS uname spoofing is set (in the SukiSU manager's SuSFS settings or a susfs4ksu module). Settings shows the spoofed version; `cat /proc/version` shows the real one.

## v3.0.4 - The ReSukiSU Improvement (May.1 2026)

### New
- Fully support KPM
- Made the workflow be able to build any GKI-based kernel, feel free to fork it for your own device/kernel. (Supports custom patches too in case your kernel requires themeeeeee, just put them in the `patches/your_device` folder and pass it to the workflow input)
- Added BaseBandGuard support, allowing to have root while preventing apps and modules touch critical files (Think it like an AppArmor for android).

### Fixed
- Root detection on some banking apps (e.g. Revolut) due to some manual hooks and configs.