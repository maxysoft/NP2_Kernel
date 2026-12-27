#!/usr/bin/env bash
set -euo pipefail

if [ ! -f "${KERNEL_DIR}/out/arch/arm64/boot/Image" ]; then
  echo "ERROR: kernel Image not found"
  exit 1
fi

cp "${KERNEL_DIR}/out/arch/arm64/boot/Image" "${ANYKERNEL_DIR}/"
cp "${KERNEL_DIR}/out/arch/arm64/boot/Image.gz" "${ANYKERNEL_DIR}/" 2>/dev/null || true

cp Scripts/anykernel.sh "${ANYKERNEL_DIR}/anykernel.sh"
cp Scripts/pstore-archive.sh "${ANYKERNEL_DIR}/"

cd "${ANYKERNEL_DIR}"
# Not named ZIP: the zip tool reads options from a variable with that name.
zip -r9 "../${ZIP_NAME:-kernel-${KERNEL_TYPE:-LineageOS}-NP2-SukiSU-Nova}.zip" ./*
