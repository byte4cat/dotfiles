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

### voxtype: pausing a meeting does not pause it

- Link: none found on 2026-12-31 (repository peteonrails/voxtype); not reported by us
- Affects: 9950x, voxtype-bin 1.4.3
- Problem 1: after `voxtype meeting pause` the status is "paused", but audio is still saved and transcribed.
- Problem 2: `voxtype meeting stop` while paused loses the audio; `mic.opus` and `mixed.opus` are 137 bytes.
- Measured on 9950x, 2026-12-31: speech played only during the pause was in the audio and in the transcript.
- Workaround: `byte4work-meeting-control` never calls `voxtype meeting pause`. It mutes the two `parec` streams of voxtype, so silence is recorded, and unmutes them before a stop. Do not pause with the voxtype command itself.
- After the fix: use `voxtype meeting pause` and `resume` in `byte4work-meeting-control` and remove the muting there and the wait for it in `byte4work-meeting-start`.
- Last check: 2026-12-31. 2.0.0 (2026-12-29) does not mention it in its release notes; not tested there.

### mt7925: stalls every 15 seconds for 3 minutes after connecting

- Link: none found on 2027-01-01 (openwrt/mt76, web search); not reported by us
- Affects: x13 (MT7925, Lenovo 17aa:e025), linux 7.3.11.arch1-2, linux-firmware-mediatek 20261224-1. The 9950x has the same chip, driver and firmware (AzureWave 1a3b:6000), not tested there.
- Problem: after connecting to a Wi-Fi, traffic stops for 0.3-0.9 s every 15 s. It ends by itself after about 186 s. Firmware or driver, not known which.
- Measured on x13, 2027-01-01: the same on the home router (5180 MHz, power saving off) and on an iPhone hotspot (5745 MHz, power saving on), so it is neither the router nor power saving. No packets lost.
- Workaround: none needed, wait 3 minutes after connecting.
- After the fix: nothing to undo.
- Last check: 2027-01-01.

## Resolved

None yet.
