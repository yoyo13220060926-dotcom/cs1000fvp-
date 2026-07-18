# Demo — Corstone-1000 FVP Login

## Goal

Show that the Corstone-1000 FVP reaches Linux login and accepts a `root`
login on the primary console.

## Preconditions

One of these must be true:

- Valid artifacts already exist under
  `~/corstone1000/build/tmp/deploy/images/corstone1000-fvp`, **or**
- a successful full rebuild has just completed.

`demo_login.sh` intentionally does **not** rebuild — if artifacts are
missing, it fails with a clear error instead of silently doing a full build.

## Steps

```bash
cd ~/corstone1000
./scripts/demo_login.sh
```

In another terminal:

```bash
telnet localhost 5000
```

Wait for:

```
corstone1000-fvp login:
```

Log in:

```
root
```

Validate:

```bash
uname -a
whoami
pwd
```

Optionally confirm stability:

```bash
exit   # should return to the login prompt
```

## Success indicators

- Linux boot logs visible on the console
- Login prompt visible
- Root shell visible after login
- All three validation commands return the expected output

## Known limitation

If the build directory has been removed and no replacement artifacts exist,
demo mode can't run — it's designed around reusing existing artifacts, not
regenerating them.
