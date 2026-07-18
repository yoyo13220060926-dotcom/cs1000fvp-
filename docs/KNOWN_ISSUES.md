# Known Issues

## Clean rebuild blocked: `python3-maturin-native`

**Symptom**

A full clean rebuild (`rm -rf build && kas build ...`) currently fails
during a native Yocto recipe with:

```
python3-maturin-native-1.12.4-r0 do_install: No wheels found
```

**Where observed**

```
build/tmp/work/x86_64-linux/python3-maturin-native/1.12.4/temp/log.do_install.<id>
```

**Impact**

- Blocks *full clean rebuild* reproducibility.
- Does **not** invalidate the previously verified manual login milestone —
  that was validated against artifacts built before this blocker appeared.

**Status**: unresolved. Next step is to pin/patch the `maturin-native`
recipe or investigate whether a newer `meta-arm` layer revision avoids the
issue.

## Placeholder deployment scripts

`flash.sh`, `verify.sh`, `package.sh`, `build.sh`, and `reset.sh` at the repo
root are currently stubs (no real logic yet) left over from early
scaffolding. They're kept in the repo as a to-do marker rather than deleted,
since they map to steps that still need real implementations:

- `build.sh` → real build invocation
- `package.sh` → generate an AppTocPackage
- `flash.sh` → flash to MRAM / hardware
- `verify.sh` → post-flash verification
- `reset.sh` → board reset

None of these represent working functionality yet — see the Roadmap in the
main [README](../README.md).

## Demo mode requires prebuilt artifacts

`demo_login.sh` does not rebuild by design. If `build/` is missing or
incomplete, it fails with a clear error rather than silently triggering a
full rebuild. See [`DEMO.md`](DEMO.md).
