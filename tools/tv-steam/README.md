# Steam Big Picture on TV

Install Steam and `edid-decode`. Set `tv_name` in [tv-steam.sh](tv-steam.sh)
to the display name reported by `edid-decode` (default `Mi TV`).

Run from this directory as your regular user.

```bash
./setup.sh
```

The installer links the launcher into `/usr/local/bin` using sudo and the
desktop entry into `~/.config/autostart`. Keep the repository in place.

Five seconds after desktop login, the launcher checks the connected displays
once. If a name matches, it runs `steam -tenfoot`. To test without logging
out, run `./tv-steam.sh` with the TV connected.
