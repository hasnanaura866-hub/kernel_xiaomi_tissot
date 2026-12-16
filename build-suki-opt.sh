#!/usr/bin/env bash
# Tissot SukiSU-Nova + SUSFS v2.3 build (perf base - matches stock -perf kernel)
# Compiler-optimized: AOSP clang-r450784e + LLD, -O3 cortex-a53
set -e
SRC=$(pwd)
CLANG_DIR=${CLANG_DIR:-/workspaces/clang-r450784e}
OUT=${OUT:-/workspaces/kout-perf}
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CLANG_TRIPLE=aarch64-linux-gnu-
export PATH=$CLANG_DIR/bin:$PATH
mkdir -p "$OUT"
if [ ! -f "$OUT/.config" ]; then
  make O="$OUT" msm8953-perf_defconfig
  scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" \
    arch/arm64/configs/xiaomi/xiaomi.config arch/arm64/configs/xiaomi/tissot.config
  cat >> "$OUT/.config" <<'EOF'
CONFIG_KSU=y
CONFIG_KSU_TAMPER_SYSCALL_TABLE=y
CONFIG_KSU_SUSFS=y
CONFIG_KSU_SUSFS_SUS_PATH=y
CONFIG_KSU_SUSFS_SUS_MOUNT=y
CONFIG_KSU_SUSFS_SUS_KSTAT=y
CONFIG_KSU_SUSFS_SPOOF_UNAME=y
CONFIG_KPROBES=y
CONFIG_KALLSYMS_ALL=y
CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE=y
# CONFIG_DEBUG_INFO is not set
CONFIG_LOCALVERSION="-tissot-suki-opt"
# CONFIG_LOCALVERSION_AUTO is not set
EOF
  sed -i '/^CONFIG_ANDROID_LOW_MEMORY_KILLER=/d; /^CONFIG_TOUCHSCREEN_SYNAPTICS_DSX=/d; /^CONFIG_TOUCHSCREEN_SYNAPTICS_DSX_v26=/d' "$OUT/.config"
  printf '# CONFIG_ANDROID_LOW_MEMORY_KILLER is not set\n# CONFIG_TOUCHSCREEN_SYNAPTICS_DSX is not set\n# CONFIG_TOUCHSCREEN_SYNAPTICS_DSX_v26 is not set\n' >> "$OUT/.config"
  make O="$OUT" HOSTCC=gcc olddefconfig
fi
make O="$OUT" -j4 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm \
  OBJCOPY=aarch64-linux-gnu-objcopy OBJDUMP=aarch64-linux-gnu-objdump STRIP=aarch64-linux-gnu-strip \
  HOSTCC=gcc CLANG_TRIPLE=aarch64-linux-gnu- \
  KCFLAGS="-O3 -march=armv8-a+crc+crypto -mtune=cortex-a53 -fno-semantic-interposition -Wno-unknown-warning-option -Wno-error=incompatible-function-pointer-types -Wno-error=incompatible-pointer-types-discards-qualifiers -Wno-error=incompatible-pointer-types" \
  Image.gz-dtb
echo "Built: $OUT/arch/arm64/boot/Image.gz-dtb"
