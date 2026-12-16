# Tissot SukiSU-Nova + SUSFS v2.3 optimized build (EvoX bka, 4.9.337)

## Compiler optimization applied
- AOSP Clang r450784e (14.0.7) + LLD (`ld.lld`), `CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm`
- `KCFLAGS=-O3 -march=armv8-a+crc+crypto -mtune=cortex-a53 -fno-semantic-interposition`
- `CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE=y`, debug info disabled
- No LTO: 4.9 tree LTO_CLANG requires GNU gold / is fragile with clang18 CAF code

## Source integration
- Base: Evolution-X-Devices/kernel_xiaomi_tissot branch `bka` (4.9.337)
- SukiSU-Nova `builtin-new` driver cloned to /tmp/SukiSU, symlinked `drivers/kernelsu -> /tmp/SukiSU/kernel`
- SUSFS v2.3 4.9 port: https://github.com/wxx9248/susfs4ksu (branch kernel-4.9-v2)
  - cp kernel_patches/fs/susfs.c fs/, include/linux/susfs.h + susfs_def.h (with uid-filter CMD defines added)
  - patch -p1 < kernel_patches/50_add_susfs_in_kernel-4.9.patch + manual CAF adaptations (fs/stat.c, fs/proc/cmdline.c, kernel/sys.c, kernel/bpf/core.c tmp decl, include/trace/bpf_probe.h (u64)5 fallback)
- Config: msm8953_defconfig + xiaomi/xiaomi.config + xiaomi/tissot.config,
  CONFIG_KSU=y CONFIG_KSU_SUSFS=y + subopts, kernel LMK disabled (userspace lmkd),
  CONFIG_TOUCHSCREEN_SYNAPTICS_DSX{,_v26} disabled (TD4310_D2/FocalTech only),
  CONFIG_LOCALVERSION="-tissot-suki-opt"

## Build
make O=/tmp/kout -j4 CC=clang LD=ld.lld ... KCFLAGS=... Image.gz-dtb

## Perf fix (v2, flashed and verified)
Plain `msm8953_defconfig` (v1) FAILED to boot to completion: vold exited
(debug options absent from stock: CONFIG_FAULT_INJECTION, FUNCTION_TRACER/
DYNAMIC_FTRACE, CGROUP_DEBUG, PAGE_EXTENSION, PANIC_ON_DATA_CORRUPTION).
Stock kernel is `-perf` (LOCALVERSION=-perf). Delta config is committed as `arch/arm64/configs/tissot_suki_perf.config`
(18-line fragment merged over msm8953-perf_defconfig + xiaomi/tissot fragments;
regenerates the exact built .config - verified identical).
Reproduce with ./build-suki-opt.sh (CLANG_DIR env = clang-r450784e tree).
