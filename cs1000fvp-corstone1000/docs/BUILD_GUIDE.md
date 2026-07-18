# Build & Login Guide — Corstone-1000 FVP

## Goal

Reach a validated Linux root login on the Corstone-1000 FVP, starting from
either a clean environment or existing build artifacts.

## Success criteria

A run counts as successful only when **all** of the following hold:

1. Build completes, or valid prebuilt artifacts already exist.
2. FVP launches from the recovery `.fvpconf`.
3. `telnet localhost 5000` shows Linux boot logs.
4. The login prompt appears: `corstone1000-fvp login:`
5. Logging in as `root` succeeds and a shell appears:
   `root@corstone1000-fvp:~#`
6. Validation commands succeed:
   ```bash
   uname -a   # includes "Linux corstone1000-fvp"
   whoami     # -> root
   pwd        # -> /home/root
   ```

Build completion alone, or FVP launch alone, is **not** sufficient to call
a run successful — only a validated root shell counts.

## Host requirements

- Ubuntu 24.04
- `bash`, `python3`, `kas`, `telnet`, `grep`, `sed`, coreutils

```bash
command -v python3 && command -v kas && command -v telnet
test -d ~/corstone1000
```

## Required environment variables

```bash
export ARM_FVP_EULA_ACCEPT=1
export LICENSE_FLAGS_ACCEPTED="Arm-FVP-EULA"
```

## Clean build procedure

```bash
cd ~/corstone1000
export ARM_FVP_EULA_ACCEPT=1
export LICENSE_FLAGS_ACCEPTED="Arm-FVP-EULA"
rm -rf build
kas build meta-arm/kas/corstone1000-fvp.yml:meta-arm/ci/debug.yml
```

Currently blocked by `python3-maturin-native` — see
[`KNOWN_ISSUES.md`](KNOWN_ISSUES.md).

## Expected artifacts

```
~/corstone1000/build/tmp/deploy/images/corstone1000-fvp/
├── corstone1000-recovery-image-corstone1000-fvp.fvpconf
├── corstone1000-recovery-image-corstone1000-fvp.cpio.gz
├── corstone1000-esp-image-corstone1000-fvp.wic
└── corstone1000-flash-firmware-image-corstone1000-fvp.wic
```

```bash
ls -lh ~/corstone1000/build/tmp/deploy/images/corstone1000-fvp
```

## Launching the FVP

```bash
cd ~/corstone1000
meta-arm/scripts/runfvp --verbose \
  build/tmp/deploy/images/corstone1000-fvp/corstone1000-recovery-image-corstone1000-fvp.fvpconf
```

The FVP opens several console ports (typically 5000–5003).
**Port 5000 is the primary Linux login console** — other ports are secure-world
or non-login consoles. Check 5000 first before assuming a run has failed.

```bash
telnet localhost 5000
```

## Expected boot flow on the primary console

1. Bootloader messages
2. Linux kernel boot logs
3. Network init
4. `/init`, tty/getty startup
5. Login banner, then:
   ```
   corstone1000-fvp login:
   ```

Log in with `root`, then run the validation commands from the Success
Criteria section above.

## Error classification

| Class | Symptom | Action |
|---|---|---|
| A — Build failure | `kas build` fails / artifacts missing | Capture the build log |
| B — FVP config failure | `runfvp` exits immediately, bad `.fvpconf` | Rebuild/validate config |
| C — Wrong console | telnet connects but no login appears | Check port 5000 first |
| D — Artifact inconsistency | Workflow expects artifacts that were removed | Rebuild or restore artifacts |
| E — Login failure | Login prompt appears but `root` login fails | Investigate separately from boot issues |
| F — Rebuild blocker | Clean rebuild stops at `python3-maturin-native` | See `KNOWN_ISSUES.md`; don't overwrite the previously validated login result |
