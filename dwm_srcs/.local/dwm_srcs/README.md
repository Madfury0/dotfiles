# X11 source collection (dwm, dmenu, st, slock, dwmblocks-async)

Personal, heavily patched suckless build used for the daily desktop session.
This directory is the `dwm_srcs` stow package in `~/.dotfiles`; it installs its
binaries into `/usr/local/bin` by default (`PREFIX` in each `config.mk`).

| Directory | Version | Purpose |
| --- | --- | --- |
| `dwm/` | 6.5 | The window manager. Source of truth for keys, tags, gaps, colors and patches. |
| `dmenu/` | 5.4 | Application launcher (`Mod+d`), with center + xresources patches. |
| `st/` | 0.9.2 | Terminal emulator (`Mod+Return`), with alpha, ligatures, scrollback, anysize and xresources patches. |
| `slock/` | 1.6 | Screen locker (drops privileges to `madfury` after unlocking). |
| `dwmblocks-async/` | git | Asynchronous status bar feeding dwm's status text. |
| `dwm.bak/` | 6.5 | Snapshot of `dwm/` from before the systray patch. Not built; useful for diffing/rollback. |

Each subdirectory has its own upstream `README`/man page and license. The
additional notes here describe *this* configuration.

## Building and installing

Build from this directory (Arch-like package names, see `~/.dotfiles/README.md`
for the full dependency list):

```sh
# everything
for d in dwm dmenu st slock dwmblocks-async; do
  (cd "$d" && sudo make clean install)
done

# or just the window manager
cd dwm && sudo make clean install
```

`make` alone builds locally; `make install` copies the binary and man page into
`/usr/local/bin` and `/usr/local/share/man/man1` (override with `DESTDIR`/`PREFIX`
at make time or edit `config.mk`). `make clean` removes built binaries/objects.

Build dependencies: a C compiler and make, X11 headers (`xorgproto`, `libx11`),
Xinerama, Xft/fontconfig/freetype2, libxcb + `xcb-res`, and for `st`, harfbuzz
and libXrender via `pkg-config`. `dwmblocks-async` needs `xcb-atom` via
`pkg-config`. Nerd Fonts (Hack Nerd Font Meslo / Symbols) plus `monospace` and
Noto Color Emoji are used for glyphs in dwm, dmenu and st.

Session startup lives in `~/.dotfiles/xinitrc/.xinitrc` (`~/.xinitrc` when
stowed): it starts `lxpolkit`, `feh`, `udiskie`, `pywal16`, `picom`, `dwmblocks`,
`dunst`, `dimmer` and `sunshine`, then runs `exec dbus-run-session dwm`.
`slock` is not bound to a key in the current config; launch it from dmenu/a
terminal.

### Editing configuration

- dwm: `dwm/config.h` is the file actually compiled (`dwm.c` includes it at
  line 376; `vanitygaps.c` is included from `config.h`). `config.def.h` is the
  template: the Makefile only copies it to `config.h` **if `config.h` does not
  exist**, so editing the template alone will not change your build. Keep both
  in sync manually. Currently they differ: `config.h` has `topbar = 1`
  (bar at top, as built) while the uncommitted `config.def.h` has `topbar = 0`
  (bar at bottom).
- dmenu: `dmenu/config.h`; st: `st/config.h`; slock: `slock/config.h`
  (user/group `madfury`); dwmblocks: `dwmblocks-async/config.h` (block
  commands, intervals and signal numbers).
- Some files in `dwm/` (`config.h`, object files, binary) are owned by root in
  this checkout. Use `sudo` for edits/rebuilds there or `chown` them first.
- After rebuilding dwm, reload it in place with `Mod+Ctrl+Shift+q`: the
  restartsig patch re-execs `argv[0]`, so run the installed binary from PATH
  rather than killing/restarting the X session.
- Test risky changes in a nested X server (`Xephyr`); there is a helper script
  named `xephyr` in the dotfiles scripts directory.

## Patches in this dwm build

Documented at the top of `dwm/config.h`; most patch sources/links are also in
`dwm/README.md`. Applied with small local modifications:

bartoggle-keybinds, bulkill, colorbar, fixmultimon, focusfullscreen,
focusmaster-return, focusmonmouse, hide-vacant-tags, preventfocusshift,
restartsig, spawntag, sticky, statuscmd, stacker, swallow, vanitygaps and xrdb.
In addition, Bakkeby's systray patch (`dwm/patches/dwm-systray-20260516-44dbc68.diff`)
was applied in commit `2012508`; the older `dwm/dwm-systray.diff` and the web
page saved as `dwm/swallow` are reference material. `transient.c` is a helper
kept by the Makefile for the transient-window patch.

## Keybindings

Everything configured in these sources: dwm first, then st, dmenu and slock.
`Mod` = `Mod4Mask` (Super / Windows key). `Mod1` = Alt. Tag numbers 1-9 map to
tags 1-9; `Mod+0` shows all tags at once.

### dwm: general, windows and layouts

| Keys | Action |
| --- | --- |
| `Mod+Return` | spawn `st` |
| `Mod+d` | dmenu (`dmenu_run`, centered, current monitor) |
| `Mod+q` | close focused window |
| `Mod+Shift+q` | kill all *other* visible windows |
| `Mod+Shift+BackSpace` | quit dwm |
| `Mod+Ctrl+Shift+q` | restart/re-exec dwm after a rebuild |
| `Mod+Ctrl+\` | reload Xresources colors and redraw (xrdb) |
| `Mod+Shift+b` | show/hide the bar |
| `Mod+Tab` | view previously selected tag |
| `Mod+j` / `Mod+k` | focus next / previous window in stack |
| `Mod+Shift+j` / `Mod+Shift+k` | push focused window down / up in stack |
| `Mod+Space` | zoom (swap focused window with master) |
| `Mod+Ctrl+Space` | focus master window |
| `Mod+Shift+Space` | toggle floating for focused window |
| `Mod+f` | toggle fullscreen |
| `Mod+Shift+s` | toggle sticky (window follows you between tags) |
| `Mod+t` | tile layout |
| `Mod+Shift+m` | monocle layout |
| `Mod+s` | spiral layout |
| `Mod+Shift+t` | dwindle layout |
| `Mod+Ctrl+l` | swap between the two active layouts |
| `Mod+Shift+i` / `Mod+Ctrl+i` | increase / decrease number of master windows |
| `Mod+h` / `Mod+l` | decrease / increase master area (`mfact` by 0.05) |

Layouts in order: tile (default), floating (`Mod+Ctrl+l` selects it), monocle,
spiral, dwindle; glyphs come from a Nerd Font. `mfact = 0.55`, `nmaster = 1`.

### Tags

| Keys | Action |
| --- | --- |
| `Mod+<1-9>` | view tag N |
| `Mod+Ctrl+<1-9>` | toggle tag N on/off in the current view |
| `Mod+Shift+<1-9>` | move focused window to tag N |
| `Mod+Ctrl+Shift+<1-9>` | toggle tag N on the focused window |
| `Mod+0` / `Mod+Shift+0` | view all tags / tag focused window to all tags |

### Monitors

| Keys | Action |
| --- | --- |
| `Mod+]` / `Mod+[` | focus next / previous monitor (`focusmon`, moves pointer too) |
| `Mod+Shift+]` / `Mod+Shift+[` | move focused window to next / previous monitor |

Note the direction values in `config.h` are `-1` for `]` and `+1` for `[`.

### Gaps (vanitygaps)

Defaults: inner horizontal/vertical 20 px each, outer horizontal 20 px, outer
vertical 30 px; `smartgaps = 0`.

| Keys | Action |
| --- | --- |
| `Mod+-` / `Mod+=` | decrease / increase all gaps by 3 px |
| `Mod+Shift+-` / `Mod+Shift+=` | reset gaps to defaults / toggle gaps off-on |
| `Mod+Alt+i` / `Mod+Alt+Shift+i` | increase / decrease all inner gaps |
| `Mod+Alt+o` / `Mod+Alt+Shift+o` | increase / decrease all outer gaps |
| `Mod+Alt+6` / `Mod+Alt+Shift+6` | inner horizontal gaps +/- |
| `Mod+Alt+7` / `Mod+Alt+Shift+7` | inner vertical gaps +/- |
| `Mod+Alt+8` / `Mod+Alt+Shift+8` | outer horizontal gaps +/- |
| `Mod+Alt+9` / `Mod+Alt+Shift+9` | outer vertical gaps +/- |

### Bar pieces (bartoggle)

| Keys | Action |
| --- | --- |
| `Mod+Ctrl+s` | toggle status text |
| `Mod+Ctrl+e` | swap foreground/background colors on tags and selected window |
| `Mod+Ctrl+r` | toggle layout indicator |
| `Mod+Ctrl+f` | toggle floating indicator |
| `Mod+Ctrl+t` | toggle window title *and* tag list (duplicate binding, see Gotchas) |

### Applications

| Keys | Application |
| --- | --- |
| `Mod+m` | `st -e termusic` |
| `Mod+w` | `librewolf` |
| `Mod+e` | `nautilus` |
| `Mod+p` / `Mod+Shift+p` | `heroic` / `lutris` |
| `Mod+Shift+d` | `discord` |
| `Mod+n` | `st -e nvim` |
| `Mod+Shift+h` | `st -e htop` |

### Scripts and media

These expect the dotfiles scripts on `PATH`
(`$XDG_CONFIG_HOME/.local/scripts`, set in `~/.zshrc`; see
`~/.dotfiles/scripts/.config/.local/scripts`) and the corresponding packages
(pamixer, brightnessctl, playerctl, scrot, etc.).

| Keys | Action |
| --- | --- |
| `Mod+Shift+n` | `dmenunotes` |
| `Mod+v` / `Mod+c` | `cliphist sel` / `cliphist add` (clipboard) |
| `Mod+Shift+a` | `dmenuvids` |
| `Mod+Ctrl+a` | `dmenuaudioswitch` |
| `Mod+Shift+d` | `rip` |
| `Mod+r` / `Mod+F2` | `rec` / `vb` |
| `Mod+Shift+grave` | `define` |
| `Mod+Shift+w` | `wallpapermenu` |
| `Mod+Shift+F1` | `screenshot color` |
| `Mod+Shift+F2` | `dmenutemp` |
| `Mod+F3` | `phototransfer` |
| `Mod+F7` / `Mod+Shift+F7` | `status-timer` / `status-timer cleanup` |
| `Mod+F10` / `Mod+F11` / `Mod+F12` | termusic previous / play-pause / next |
| `Mod+Shift+F11` | `playerctl play-pause` (any player) |
| `XF86AudioRaiseVolume` / `LowerVolume` / `Mute` | `pamixer` +/-5 or toggle, then refresh dwmblocks volume block (`kill -44`) |
| `XF86AudioMicMute` | `pamixer --default-source -t` |
| `XF86MonBrightnessUp` / `Down` | `brightnessctl` +/-10% |
| `XF86Display` | `toggle-display` |
| `Print` | `screenshot` |

### Mouse (dwm)

| Button | Context | Action |
| --- | --- | --- |
| `Mod`+left / middle / right drag | window | move / reset gaps / resize |
| `Mod`+scroll up / down | window | grow / shrink all gaps |
| middle click | window title | zoom |
| left / middle / right click | tag bar | view tag / tag window / toggle view |
| `Mod`+left / right click | tag bar | tag / toggle-tag window |
| middle click | root window | show/hide bar |
| left, middle, right, scroll up/down, `Shift`+left | status text | signal status bar with button 1-6 |
| `Shift`+right click | status text | open `dwmblocks-async/config.h` in `st -e nvim` |

### st (terminal)

`st` uses two prefixes: `Alt` (`MODKEY`) and `Alt+Shift` (`TERMMOD`). These are
st's own shortcuts; normal shell shortcuts are passed through to the program
running in the terminal.

| Keys | Action |
| --- | --- |
| `Alt+Shift+K` / `Alt+Shift+J` | increase / decrease font size (`zoom`, +/-1) |
| `Alt+Shift+Home` | reset font size |
| `Alt+c` / `Alt+v` | copy selection / paste clipboard |
| `Alt+Shift+Y` | paste primary selection |
| `Shift+Insert` | paste primary selection |
| `Alt+k` / `Alt+j` | scroll one line up / down with the keyboard |
| `Alt+a` / `Alt+s` / `Alt+d` | decrease / increase / reset transparency (alpha) |
| `Alt+Shift+NumLock` | toggle numlock handling |
| `Break` | send break |
| `Ctrl+Print` / `Shift+Print` / `Print` | toggle printer / print screen / print selection |

st mouse bindings:

| Button | Action |
| --- | --- |
| scroll up / down | scroll back / forward one line |
| middle click (on release) | paste primary selection |
| `Shift`+scroll up / down | send Shift+PageUp / Shift+PageDown |
| scroll with other modifiers | send Ctrl+Y (up) / Ctrl+E (down) |

### dmenu (launcher)

`Ctrl` bindings (emacs-style):

| Keys | Action |
| --- | --- |
| `Ctrl+a` / `Ctrl+e` | start / end of input |
| `Ctrl+b` / `Ctrl+f` | left / right one character |
| `Ctrl+Left` / `Ctrl+Right` | left / right one word |
| `Ctrl+h` / `Ctrl+d` | delete character before / after cursor |
| `Ctrl+u` / `Ctrl+k` | delete to start / end of input |
| `Ctrl+w` | delete previous word |
| `Ctrl+i` | insert tab |
| `Ctrl+n` / `Ctrl+p` | next / previous item |
| `Ctrl+j` / `Ctrl+k` / `Ctrl+m` / `Ctrl+Return` | accept selection |
| `Ctrl+c` / `Ctrl+g` | cancel (Escape) |
| `Ctrl+y` / `Ctrl+Shift+y` | paste primary selection / clipboard |
| `Ctrl+[` | quit with exit status 1 |

`Alt` bindings:

| Keys | Action |
| --- | --- |
| `Alt+b` / `Alt+f` | previous / next word |
| `Alt+g` / `Alt+G` | start / end of input |
| `Alt+h` / `Alt+l` | previous / next item (vim-style) |
| `Alt+j` / `Alt+k` | next / previous page |

Unmodified keys:

| Keys | Action |
| --- | --- |
| `Left` / `Right` | move input cursor |
| `Up` / `Down` | previous / next item |
| `PageUp` / `PageDown` | previous / next page |
| `Home` / `End` | start / end of input or list |
| `Tab` | complete the selected item into the input |
| `Return` / `KP Enter` | accept selection |
| `Shift+Return` | output typed text instead of the selection |
| `Ctrl+Return` | output selection but keep dmenu open |
| `BackSpace` / `Delete` | delete character before / at cursor |
| `Escape` | cancel |

Keypad equivalents (`KP_Enter`, `KP_Left/Right/Up/Down`, `KP_Home/End`,
`KP_Prior/Next`, `KP_Delete`) work wherever the non-keypad key is listed.

### slock (screen locker)

| Keys | Action |
| --- | --- |
| type password + `Return` | unlock (keypad Enter works too) |
| `BackSpace` | delete one character |
| `Escape` / `Ctrl+u` | clear the entered password |
| wrong password | bell + red screen; empty input counts as failure (`failonclear = 1`) |

## Status bar, colors and appearance

`dwmblocks-async/config.h` defines seven blocks: internet (1 s), volume (1 s,
signal 8), memory (10 s, signal 4), CPU (10 s, signal 5), load average (10 s,
signal 6), battery (5 s, signal 9) and date (1 s, signal 10). Commands are the
`sb-*` scripts from the dotfiles scripts directory. Blocks are separated by
`" | "`, clickable blocks receive the mouse button as `$BLOCK_BUTTON` via
`SIGRTMIN+signal` (the statuscmd patch in dwm determines which block was
clicked). External updates use the same signals — e.g. the volume keys send
`kill -44 $(pidof dwmblocks)`; `kill -10` refreshes every block.

Nine tags (`1`-`9`), 1 px borders, 32 px snap, no smart gaps. Fonts:
`Hack Nerd Font Meslo:size=20`, `monospace:size=18`, Noto Color Emoji. The
fallback palette in `dwm/config.h` is a Nord variant; the xrdb patch reads
`dwm.normbordercolor`, `dwm.normbgcolor`, `dwm.normfgcolor`,
`dwm.selbordercolor`, `dwm.selbgcolor` and `dwm.selfgcolor` from the X resource
database. `~/.dotfiles/wal/.config/wal/templates/xrdb_extra` generates those
from pywal16; after changing colors, merge the resources and press
`Mod+Ctrl+\` to apply them live.

## Gotchas

- `Mod+Ctrl+t` is bound twice (`togglebartitle` and `togglebartags`) and
  `Mod+Shift+d` is bound twice (`discord` and `rip`). dwm's keypress handler
  runs **all** matching bindings without breaking, so both actions fire.
- `config.h` and `config.def.h` have drifted (bar position); build uses
  `config.h`. See "Editing configuration" above.
- `Shift`+right-click on the status bar opens `dwmblocks-async/config.h` in
  nvim (the old `~/.local/src/dwmblocks/blocks.h` target was stale). It uses
  the full `~/.dotfiles/...` path because the stow symlink `~/.local/dwm_srcs`
  currently points at `../dotfiles/...` (missing dot) and is broken.
- The commented-out stacker bindings (`` ` ``, `q`, `a`, `z`, `x`) and the
  "kill all in tag" binding are not active; uncomment them in `config.h` if
  wanted.
- Swallow rules treat `St` as a terminal; `fzfmenu` is floating and never
  swallowed, `Event Tester` is never swallowed. Adjust `rules[]` for other apps.
- `tagexec[]` is prepared for middle-clicking a tag (spawns `st`), but there is
  no `Button2` binding on `ClkTagBar` in `buttons[]`, so it is currently inert.

## References

- [dwm](https://dwm.suckless.org), [dmenu](https://dmenu.suckless.org),
  [st](https://st.suckless.org), [slock](https://tools.suckless.org/slock/),
  [dwmblocks-async](https://github.com/UtkarshVerma/dwmblocks-async)
- [suckless patches](https://dwm.suckless.org/patches/),
  [patch management with Quilt](https://codeberg.org/mok0/suckless-patches)
- Original build notes and screenshots: `dwm/README.md`, `dwm/bread_dwm.png`
- Upstream licenses apply to each component (`LICENSE` in every directory).
