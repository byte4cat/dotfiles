# Upstream issues

Problems in software we do not maintain that affect our machines. Each entry says
what we do about it until it is fixed, and what to undo afterwards.

- Check: `gh issue view <number> -R <owner>/<repo>` (works for pull requests too), then update "Last check".
- A merged fix only helps once the installed version contains it: compare with `pacman -Q <package>`.
- When a fix is installed, do "After the fix" and move the entry to "Resolved".

## Open

### hyprwm/hyprlock#1107: unlock waits until the finger is lifted

- Link: https://github.com/hyprwm/hyprlock/issues/1107
- Affects: x13 (Synaptics reader), hyprlock 0.9.8
- Problem: after a match hyprlock calls `VerifyStop` and waits for the answer before it unlocks. The reader answers when the finger is lifted, and nothing is drawn until then. A failed match blocks the same way.
- Measured on x13, 2026-12-31, one unlock: match after 0.27 s, finger lifted at 1.78 s, unlocked at 2.6 s.
- Workaround: `FILL_MICROSECS` in `byte4work-lock-fingerprint` ends the animation before the match, and the theme `arch-01.conf` has a short `fadeOut`. Tap the reader instead of holding the finger. We do not patch hyprlock.
- After the fix: raise `FILL_MICROSECS` to about 450000 so the fill is easier to see.
- Last check: 2026-12-31, open, no fix.

### hyprwm/hyprlock#1062: SIGUSR2 can freeze hyprlock

- Link: https://github.com/hyprwm/hyprlock/pull/1062 (pull request with the fix)
- Affects: every machine that refreshes hyprlock with SIGUSR2, hyprlock 0.9.8
- Problem: the signal handler does the whole refresh itself and can deadlock. In our stress test, signals sent during the unlock froze 1 of 50 runs.
- Workaround: send no SIGUSR2. The fingerprint label in `arch-01.conf` reads its glyph every 33 ms instead, which costs some CPU while locked.
- After the fix: the label could use `cmd[update:0]` with SIGUSR2 and stop polling.
- Last check: 2026-12-31, pull request open, not merged.

## Resolved

None yet.
