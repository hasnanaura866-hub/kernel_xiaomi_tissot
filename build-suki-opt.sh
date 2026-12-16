#!/usr/bin/env bash
# Tissot SukiSU-Nova + SUSFS v2.3 build (perf base - matches stock -perf kernel)
# Compiler-optimized: AOSP clang-r450784e + LLD, -O3 cortex-a53
set -e
SRC=$(pwd)
CLANG_DIR=${CLANG_DIR:-/workspaces/clang-r450784e}
OUT=${OUT:-/workspaces/kout-perf}
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
export CLANG_TRIPLE=aarch64-linux-gnu-
export PATH=$CLANG_DIR/bin:$PATH
mkdir -p "$OUT"
if [ ! -f "$OUT/.config" ]; then
  make O="$OUT" msm8953-perf_defconfig
  scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" \
    arch/arm64/configs/xiaomi/xiaomi.config \
    arch/arm64/configs/xiaomi/tissot.config \
    arch/arm64/configs/tissot_suki_perf.config
  make O="$OUT" HOSTCC=gcc olddefconfig
fi
make O="$OUT" -j4 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm \
  OBJCOPY=aarch64-linux-gnu-objcopy OBJDUMP=aarch64-linux-gnu-objdump STRIP=aarch64-linux-gnu-strip \
  HOSTCC=gcc CLANG_TRIPLE=aarch64-linux-gnu- \
  KCFLAGS="-O3 -march=armv8-a+crc+crypto -mtune=cortex-a53 -fno-semantic-interposition -Wno-unknown-warning-option -Wno-error=incompatible-function-pointer-types -Wno-error=incompatible-pointer-types-discards-qualifiers -Wno-error=incompatible-pointer-types" \
  Image.gz-dtb
echo "Built: $OUT/arch/arm64/boot/Image.gz-dtb"
