# broadcom-sta-fixes — Claude Code Project Notes

## What this project is

Kernel compatibility patches for the Broadcom STA (`wl`) out-of-tree driver, package `broadcom-sta-dkms` version 6.30.223.271, targeting Linux kernel 6.17+.

This repo contains **only patches and scripts** — no Broadcom source. The driver source lives at `/usr/src/broadcom-sta-6.30.223.271` after the dkms package is installed.

## Repo structure

```
0001-makefile-use-ccflags-y-and-srcdir.patch   Makefile build system modernization
0002-linuxver-add-6.17-compat-defines.patch    Timer API compat shims for 6.17
0003-cfg80211-add-radio_idx-for-6.17.patch     cfg80211 callback signature updates
reapply-patches.sh                             Applies all patches + triggers dkms rebuild
README.md                                      User-facing GitHub documentation
SESSIONS.md                                    Work session log
```

## Patch details

### 0001 — Makefile
- `EXTRA_CFLAGS` → `ccflags-y` (kernel dropped support for the old variable)
- `EXTRA_LDFLAGS` → `ldflags-y`
- `$(src)` → `$(SRCDIR)` (explicit variable, set as `$(shell pwd)`)
- `M=\`pwd\`` → `M=$(SRCDIR)` (avoids backtick expansion issues under dkms)
- Removes now-redundant inline comments

### 0002 — linuxver.h
Adds at the end of the file, guarded by `#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 17, 0)`:
- `from_timer()` — replaced by `container_of` idiom, provided as a compat macro
- `del_timer()` → `timer_delete()`
- `del_timer_sync()` → `timer_delete_sync()`

### 0003 — wl_cfg80211_hybrid.c
The `cfg80211` interface in 6.17 added `int radio_idx` to:
- `set_wiphy_params(wiphy, radio_idx, changed)`
- `set_tx_power(wiphy, wdev, radio_idx, type, mbm)` — also `s32` → `int` for mbm/return
- `get_tx_power(wiphy, wdev, radio_idx, link_id, dbm)` — also `s32` → `int`, adds `unsigned int link_id`

All changes are `#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 17, 0)` / `#elif` guarded for older kernel compatibility.

## Working with this project

When editing patches, the format is standard unified diff (`patch -p0`). Patches apply relative to the driver source root (`/usr/src/broadcom-sta-6.30.223.271`), so paths in the patch headers do not include that prefix.

To test a change:
1. Edit or create a patch file
2. Run `sudo ./reapply-patches.sh`
3. Check `dkms status` and `sudo modprobe wl`

## Known constraints

- Driver version is pinned to `6.30.223.271` — if distros ship a newer version the source path and dkms module version in `reapply-patches.sh` would need updating
- Patches are `-p0` (no strip), applied with `-d $SRC_DIR`
- The `patch -N` flag makes them idempotent (skip already-applied hunks)
