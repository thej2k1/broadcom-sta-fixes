# Session Log

## 2026-06-28 — Initial patch development

**Goal:** Get `broadcom-sta-dkms` 6.30.223.271 building on Linux kernel 6.17.

**Kernel:** 6.17.0-35-generic  
**Driver:** broadcom-sta-dkms 6.30.223.271  
**Machine:** Ubuntu (Debian-based)

### Build errors encountered

1. **Makefile — `EXTRA_CFLAGS` deprecated**
   - Kernel 6.17 removed support for `EXTRA_CFLAGS` and `EXTRA_LDFLAGS` in external module Makefiles
   - Fix: rename to `ccflags-y` / `ldflags-y` throughout
   - Also replaced `$(src)` with explicit `$(SRCDIR) := $(shell pwd)` to fix include paths under dkms (dkms changes directory during build, making `$(src)` unreliable)
   - Replaced `M=\`pwd\`` with `M=$(SRCDIR)` for the same reason

2. **linuxver.h — timer API removed**
   - `from_timer()`, `del_timer()`, `del_timer_sync()` no longer exist in 6.17
   - They were renamed/replaced: `del_timer` → `timer_delete`, `del_timer_sync` → `timer_delete_sync`
   - Fix: added compat `#define`s at the bottom of linuxver.h, guarded by `KERNEL_VERSION(6, 17, 0)`

3. **wl_cfg80211_hybrid.c — cfg80211 callback signatures changed**
   - Linux 6.17 added `int radio_idx` to `set_wiphy_params`, `set_tx_power`, and `get_tx_power`
   - `get_tx_power` also gained `unsigned int link_id`
   - Return types and some parameter types changed from `s32` to `int`
   - Fix: added `#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 17, 0)` / `#elif` blocks for all three functions (both forward declarations and definitions)

### Outcome

All three patches applied successfully. Module built and installed via dkms. WiFi working on kernel 6.17.

---

## 2026-07-06 — Repo packaging for GitHub

**Goal:** Package the patches for public release on GitHub.

- Added `README.md` with usage instructions, patch table, manual apply steps, dpkg hook automation tip, and license section
- Added `CLAUDE.md` with project notes for Claude Code
- Added `SESSIONS.md` (this file)
- Added `.gitignore`
- Confirmed no Broadcom source or binaries included — repo is patches + scripts only
