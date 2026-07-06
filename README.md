# broadcom-sta-fixes

Kernel compatibility patches for the Broadcom STA wireless driver (`broadcom-sta-dkms` v6.30.223.271) on Linux 6.17+.

> **Note:** This repository contains only patch files and scripts — no Broadcom source code or binaries. You must have `broadcom-sta-dkms` installed from your distribution's package manager.

---

## The problem

The proprietary Broadcom STA driver (`wl`) has not been updated to track recent Linux kernel API changes. On kernel 6.17, it fails to build with errors like:

- `EXTRA_CFLAGS` and `EXTRA_LDFLAGS` are no longer accepted by the kernel build system (replaced by `ccflags-y` / `ldflags-y`)
- `from_timer()`, `del_timer()`, and `del_timer_sync()` are removed or renamed
- `cfg80211` callbacks (`set_wiphy_params`, `set_tx_power`, `get_tx_power`) gained a new `radio_idx` parameter

## Patches

| Patch | File | What it fixes |
|---|---|---|
| `0001` | `Makefile` | Replace `EXTRA_CFLAGS`/`EXTRA_LDFLAGS` with `ccflags-y`/`ldflags-y`; use `SRCDIR` instead of `pwd` backticks |
| `0002` | `src/include/linuxver.h` | Add compat `#define`s for `from_timer`, `del_timer`, `del_timer_sync` on 6.17+ |
| `0003` | `src/wl/sys/wl_cfg80211_hybrid.c` | Add `radio_idx` parameter to `set_wiphy_params`, `set_tx_power`, and `get_tx_power` for 6.17+ |

## Requirements

- Linux kernel 6.17 (patches are safe to apply on earlier kernels too — all 6.17-specific changes are guarded by `#if LINUX_VERSION_CODE`)
- `broadcom-sta-dkms` version **6.30.223.271** installed
- `dkms`, `patch`, `build-essential` / equivalent kernel headers package

Install on Debian/Ubuntu:

```bash
sudo apt install broadcom-sta-dkms dkms linux-headers-$(uname -r)
```

## Usage

Clone this repository anywhere, then run the script as root:

```bash
git clone https://github.com/YOUR_USERNAME/broadcom-sta-fixes.git
cd broadcom-sta-fixes
sudo ./reapply-patches.sh
```

The script will:
1. Apply all three patches to `/usr/src/broadcom-sta-6.30.223.271`
2. Rebuild the module with `dkms build`
3. Install the module with `dkms install`

Patches are idempotent — if already applied, they are skipped safely.

### Re-applying after a package update

If `broadcom-sta-dkms` is upgraded or reinstalled, the source tree is overwritten and the patches must be reapplied:

```bash
sudo ./reapply-patches.sh
```

You may also want to automate this — see [Automating with dpkg hooks](#automating-with-dpkg-hooks) below.

## Applying patches manually

If you prefer not to use the script:

```bash
SRC=/usr/src/broadcom-sta-6.30.223.271
sudo patch -N -p0 -d "$SRC" < 0001-makefile-use-ccflags-y-and-srcdir.patch
sudo patch -N -p0 -d "$SRC" < 0002-linuxver-add-6.17-compat-defines.patch
sudo patch -N -p0 -d "$SRC" < 0003-cfg80211-add-radio_idx-for-6.17.patch
sudo dkms build -m broadcom-sta -v 6.30.223.271 --all
sudo dkms install -m broadcom-sta -v 6.30.223.271 --all
```

## Automating with dpkg hooks

To automatically reapply patches whenever `broadcom-sta-dkms` is reinstalled, create a dpkg post-install hook:

```bash
sudo tee /etc/apt/apt.conf.d/99broadcom-sta-fixes <<'EOF'
DPkg::Post-Invoke {"if dpkg -l broadcom-sta-dkms 2>/dev/null | grep -q '^ii'; then /path/to/broadcom-sta-fixes/reapply-patches.sh; fi";};
EOF
```

Replace `/path/to/broadcom-sta-fixes` with the actual clone path.

## Verifying the module loaded

After install, load the module and check:

```bash
sudo modprobe wl
dkms status -m broadcom-sta -v 6.30.223.271
lsmod | grep wl
```

## Kernel version compatibility

| Kernel | Status |
|---|---|
| < 6.14 | Not tested with these patches (original driver likely works unpatched) |
| 6.14 – 6.16 | Patch 0001 + 0002 may be needed; 0003 not required |
| 6.17+ | All three patches required |

## License

The patch files and shell script in this repository are released under **CC0 1.0 Universal** (public domain dedication). Do whatever you want with them.

The Broadcom STA driver itself is proprietary software owned by Broadcom. This repository does not distribute any Broadcom source code or binaries. See `/usr/share/doc/broadcom-sta-dkms/copyright` on your system for the driver's license terms.
