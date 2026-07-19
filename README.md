# Corstone-1000 FVP — Linux Login Reproduction (Work in Progress)

## What this is

This repo documents my hands-on exploration of Arm's **Corstone-1000 Fixed
Virtual Platform (FVP)** — a software simulator for Arm's Corstone-1000
reference SoC (a heterogeneous Cortex-A + Cortex-M design aimed at
Linux-capable edge/IoT devices). Using Arm's official Yocto/`kas` build flow,
I built a Linux image for the platform and reached a working root login
inside the simulated environment.

**This is a work in progress, not a finished product.** See the Status
section below for exactly what has and hasn't been verified — I'd rather be
precise about that than overstate it.

<img width="953" height="724" alt="螢幕擷取畫面 2026-03-24 031822" src="https://github.com/user-attachments/assets/07934fff-98dc-466f-9256-7ede0ab14e9c" />

## Status

### ✅ Verified working
- Built the `corstone1000-fvp` Yocto image via:
  ```bash
  kas build meta-arm/kas/corstone1000-fvp.yml:meta-arm/ci/debug.yml
  ```
- Launched the FVP simulator and connected to the boot console over
  `telnet localhost 5000`
- Reached the `corstone1000-fvp login:` prompt
- Logged in as `root` and confirmed a working shell:
  - `uname -a` → reports `Linux corstone1000-fvp`
  - `whoami` → `root`
  - `pwd` → `/home/root`

### 🚧 Blocked / not yet done
- A **clean rebuild currently fails** at:
  ```
  python3-maturin-native-1.12.4-r0 do_install: No wheels found
  ```
  This is a Yocto native-recipe issue, not something specific to my changes —
  root cause not yet resolved. See [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).
- No custom image modification has shipped yet — this package currently
  reproduces the *stock* reference login flow, not a customized edge image.
  The `flash` / `package` / `verify` steps referenced in the build guide are
  not yet implemented here.
- Everything so far runs on the **FVP simulator**, not physical hardware.

## Environment

- Host: Ubuntu 24.04
- Board target: Arm Corstone-1000 FVP (Fixed Virtual Platform)
- Tools: `kas`, Yocto/Poky, Python 3.11+, `telnet`, Arm GNU toolchain
- Reference docs: [Arm Corstone-1000 documentation](https://corstone1000.docs.arm.com)

## Quick start (requires prebuilt artifacts)

```bash
git clone <this-repo>
cd cs1000fvp-corstone1000
./scripts/demo_login.sh
# in another terminal:
telnet localhost 5000
```

## Full rebuild (from a clean environment)

```bash
./scripts/full_rebuild_login.sh
```

⚠️ Currently fails at the `python3-maturin-native` step — see
[`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).

## Docs

- [`docs/BUILD_GUIDE.md`](docs/BUILD_GUIDE.md) — full build/launch/login/validation walkthrough
- [`docs/DEMO.md`](docs/DEMO.md) — step-by-step demo instructions
- [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md) — current blockers

## Roadmap

- [ ] Resolve the `python3-maturin-native` build failure
- [ ] Get a full clean rebuild working end-to-end
- [ ] Implement an actual custom edge-image modification (not just stock boot)
- [ ] Move from the FVP simulator to physical hardware
