#!/usr/bin/env bash
set -euo pipefail

cd "${KERNEL_DIR}"

defconfig_targets=()
defconfig_paths=()
if [ -n "${DEFCONFIG:-}" ]; then
  for def in ${DEFCONFIG}; do
    if echo "${def}" | grep -q '^/'; then
      def_path="${def#/}"
    else
      def_path="arch/arm64/configs/${def}"
    fi

    if [ ! -f "${def_path}" ]; then
      echo "Defconfig path not found: ${def_path}" >&2
      exit 1
    fi

    def_target="$(basename "${def_path}")"
    if [ "${def_path}" != "arch/arm64/configs/${def_target}" ]; then
      cp "${def_path}" "arch/arm64/configs/${def_target}"
    fi

    defconfig_targets+=("${def_target}")
    defconfig_paths+=("arch/arm64/configs/${def_target}")
  done
fi

if [ "${#defconfig_targets[@]}" -lt 1 ]; then
  echo "No defconfig provided" >&2
  exit 1
fi

frags=()
if [ -n "${DEFCONFIG_FRAGS:-}" ]; then
  for frag in ${DEFCONFIG_FRAGS}; do
    if [ -f "${frag}" ]; then
      frags+=("${frag}")
    elif [ -f "arch/arm64/configs/${frag}" ]; then
      frags+=("arch/arm64/configs/${frag}")
    else
      echo "Skipping missing defconfig fragment: ${frag}"
    fi
  done
fi

make ${MAKE_ARGS} "${defconfig_targets[0]}"

merge_frags=()
if [ "${#defconfig_paths[@]}" -gt 1 ]; then
  merge_frags+=("${defconfig_paths[@]:1}")
fi
if [ "${#frags[@]}" -gt 0 ]; then
  merge_frags+=("${frags[@]}")
fi

if [ "${#merge_frags[@]}" -gt 0 ]; then
  if [ -x "scripts/kconfig/merge_config.sh" ]; then
    scripts/kconfig/merge_config.sh -m -O out out/.config "${merge_frags[@]}"
  else
    echo "merge_config.sh not found; cannot apply defconfig fragments" >&2
    exit 1
  fi
fi

EXTRA_CFG="out/ci-extra.config"
: > "${EXTRA_CFG}"
echo "CONFIG_KSU=y" >> "${EXTRA_CFG}"

if [ "${SUSFS_SUPPORT}" = "true" ]; then
  echo "CONFIG_KSU_SUSFS=y" >> "${EXTRA_CFG}"
fi

if [ "${KPM_SUPPORT}" = "true" ]; then
  echo "CONFIG_KPM=y" >> "${EXTRA_CFG}"
  echo "CONFIG_KALLSYMS=y" >> "${EXTRA_CFG}"
  echo "CONFIG_KALLSYMS_ALL=y" >> "${EXTRA_CFG}"
  echo "CONFIG_KPROBES=y" >> "${EXTRA_CFG}"
  # Must equal the ABI compiled into the kpimg below, not the one in its tag's source (SPEC V9).
  if ! grep -q '^#define SUKISU_KPM_ABI_VERSION 2$' KernelSU/kernel/extension/kpm/bridge.h; then
    echo "ERROR: SukiSU KPM bridge ABI differs from the pinned kpimg 0.14.0 (ABI 2); KPM would never load (SPEC V9)." >&2
    exit 1
  fi
fi

if [ "${BBG_SUPPORT}" = "true" ]; then
  echo "CONFIG_BBG=y" >> "${EXTRA_CFG}"
fi

if [ "${DROIDSPACES_SUPPORT:-false}" = "true" ]; then
  # Droidspaces-OSS GKI support. kABI-safe only when paired with the
  # patches/droidspaces kABI fixes applied in the workflow.
  echo "CONFIG_SYSVIPC=y" >> "${EXTRA_CFG}"
  echo "CONFIG_POSIX_MQUEUE=y" >> "${EXTRA_CFG}"
  echo "CONFIG_IPC_NS=y" >> "${EXTRA_CFG}"
  echo "CONFIG_PID_NS=y" >> "${EXTRA_CFG}"
  echo "CONFIG_DEVTMPFS=y" >> "${EXTRA_CFG}"
  echo "CONFIG_NETFILTER_XT_MATCH_ADDRTYPE=y" >> "${EXTRA_CFG}"
  # Docker unsafe-procfs fix
  echo "CONFIG_USER_NS=y" >> "${EXTRA_CFG}"
  # UFW support
  echo "CONFIG_NETFILTER_XT_TARGET_REJECT=y" >> "${EXTRA_CFG}"
  echo "CONFIG_NETFILTER_XT_TARGET_LOG=y" >> "${EXTRA_CFG}"
  echo "CONFIG_NETFILTER_XT_MATCH_RECENT=y" >> "${EXTRA_CFG}"
  # Fail2ban support
  echo "CONFIG_IP_SET=y" >> "${EXTRA_CFG}"
  echo "CONFIG_IP_SET_HASH_IP=y" >> "${EXTRA_CFG}"
  echo "CONFIG_IP_SET_HASH_NET=y" >> "${EXTRA_CFG}"
  echo "CONFIG_NETFILTER_XT_SET=y" >> "${EXTRA_CFG}"
  # xattr + posix acl on tmpfs (NixOS support)
  echo "CONFIG_TMPFS_POSIX_ACL=y" >> "${EXTRA_CFG}"
fi

if [ "${RCU_LAZY_SUPPORT:-false}" = "true" ]; then
  echo "CONFIG_RCU_LAZY=y" >> "${EXTRA_CFG}"
  cmdline=$(sed -n 's/^CONFIG_CMDLINE="\(.*\)"$/\1/p' out/.config)
  echo "CONFIG_CMDLINE=\"${cmdline:+${cmdline} }rcu_nocbs=0-7\"" >> "${EXTRA_CFG}"
fi

# TCP BBR congestion control. Without TCP_CONG_ADVANCED Kconfig drops both BBR symbols.
echo "CONFIG_TCP_CONG_ADVANCED=y" >> "${EXTRA_CFG}"
echo "CONFIG_TCP_CONG_BBR=y" >> "${EXTRA_CFG}"
echo "CONFIG_DEFAULT_BBR=y" >> "${EXTRA_CFG}"
for sym in BIC WESTWOOD HTCP; do echo "# CONFIG_TCP_CONG_${sym} is not set" >> "${EXTRA_CFG}"; done

# ZRAM default compressor (takes effect on arter97; silent no-op on GKI ACK 5.10 targets)
echo "CONFIG_ZRAM_DEF_COMP_ZSTD=y" >> "${EXTRA_CFG}"

# BPF JIT (idempotent on GKI base; hardens against interpreter-side-channel attacks)
echo "CONFIG_BPF_JIT=y" >> "${EXTRA_CFG}"
echo "CONFIG_BPF_JIT_ALWAYS_ON=y" >> "${EXTRA_CFG}"

# Futex + priority inheritance (mandated by GKI android-base.cfg; explicit for clarity)
echo "CONFIG_FUTEX=y" >> "${EXTRA_CFG}"
echo "CONFIG_FUTEX_PI=y" >> "${EXTRA_CFG}"

# The full-LTO link of vmlinux.o runs out of memory on the 16 GB GitHub runner.
if grep -q '^CONFIG_LTO_CLANG_FULL=y' out/.config; then
  echo "# CONFIG_LTO_CLANG_FULL is not set" >> "${EXTRA_CFG}"
  echo "CONFIG_LTO_CLANG_THIN=y" >> "${EXTRA_CFG}"
fi

cat "${EXTRA_CFG}" >> out/.config
make ${MAKE_ARGS} olddefconfig

# olddefconfig silently discards any symbol the Kconfig tree does not declare. That is
# how CONFIG_KSU_SUSFS was dropped for months while the build stayed green and the
# release notes still said "SUSFS: true". Fail the build instead.
required=("CONFIG_KSU" "CONFIG_TCP_CONG_BBR" "CONFIG_DEFAULT_BBR")
if [ "${SUSFS_SUPPORT}" = "true" ]; then required+=("CONFIG_KSU_SUSFS" "CONFIG_KSU_SUSFS_PRIORITY_UID_FILTER"); fi
if [ "${KPM_SUPPORT}" = "true" ]; then required+=("CONFIG_KPM"); fi
if [ "${BBG_SUPPORT}" = "true" ]; then required+=("CONFIG_BBG"); fi
if [ "${RCU_LAZY_SUPPORT:-false}" = "true" ]; then required+=("CONFIG_RCU_LAZY"); fi
if grep -q '^CONFIG_LTO_CLANG_THIN=y' "${EXTRA_CFG}"; then required+=("CONFIG_LTO_CLANG_THIN"); fi

missing=()
for sym in "${required[@]}"; do
  grep -q "^${sym}=y" out/.config || missing+=("${sym}")
done
if [ "${RCU_LAZY_SUPPORT:-false}" = "true" ]; then
  grep -q '^CONFIG_CMDLINE=".*rcu_nocbs=0-7' out/.config || missing+=("rcu_nocbs=0-7 in CONFIG_CMDLINE")
fi
if [ "${#missing[@]}" -gt 0 ]; then
  echo "ERROR: requested feature(s) absent from out/.config: ${missing[*]}" >&2
  echo "The symbol is not declared by the checked-out sources; the feature would compile out silently." >&2
  exit 1
fi
[ -f scripts/setlocalversion ] && sed -i 's/-dirty//g' scripts/setlocalversion || true

JOBS=$(nproc)
make -j"${JOBS}" ${MAKE_ARGS} Image KCFLAGS="-Wno-error"

if [ "${KPM_SUPPORT}" = "true" ]; then
  cd out/arch/arm64/boot/
  # The 0.14.0 tag is mutable; the checksums are the real pin.
  kp=https://github.com/SukiSU-Nova/SukiSU_KernelPatch_patch/releases/download/0.14.0
  curl -fsSLo kptools-linux "${kp}/kptools-linux"
  curl -fsSLo kpimg "${kp}/kpimg"
  sha256sum -c - <<'EOF'
a6b912ca964d35427d7fbcd87273abac604970e9746fa0613362be971f07259d  kptools-linux
ab020f31ca1c058603917e46d8a6691fbce0dd5cdc135a9cd8dc780e89472716  kpimg
EOF
  chmod +x ./kptools-linux
  ./kptools-linux -p -i Image -k kpimg -o oImage
  # patch_linux 0.14.0 exited 0 after embedding a 16-byte stub kpimg, and release #22 died on its first instruction.
  ./kptools-linux -l -i oImage > kpatch-info.txt 2>&1
  if ! grep -qx 'patched=true' kpatch-info.txt || ! grep -qx 'version=0xe00' kpatch-info.txt; then
    echo "ERROR: oImage is not patched with kpimg 0.14.0 (SPEC V9):" >&2
    cat kpatch-info.txt >&2
    exit 1
  fi
  rm -f ./Image
  mv ./oImage ./Image
fi
