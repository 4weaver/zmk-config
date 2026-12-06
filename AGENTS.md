# AGENTS.md

## Overview

ZMK configuration for an **Eyelash Sofle** (nice!nano v2, Nice!View on both halves, one encoder on the left, a 5-way hat on the right). The keymap is QWERTY. GASC home-row mods are on Base, with S promoted to the WM layer (`u_lt_hr`), L kept as native `RALT`, and `S + F` entering a pure `LALT` overlay (`ALT` layer) for right-hand Alt combos. `th-l4` is unused to maintain 54-key parity with the Silakka54. Colemak-DH is not in this keymap.

The shield and ZMK source come from the vendor tree, not stock ZMK. `config/west.yml` pins Cormoran's `v0.3-branch+dya` plus that tree's modules, and pulls the shield from [a741725193/zmk-sofle](https://github.com/a741725193/zmk-sofle). Do not copy the shield into this repo.

`config/lily58.keymap` is the Silakka54 (54 keys, built as the upstream `lily58` shield). It is still in use and is built alongside the Sofle. It follows the Sofle's layers 0–9 at the same indices (including TMUX_S and ALT; no Eye1/Eye2); the header comment lists what did not fit.

## YAML keymap tooling

Editable YAML sources and Deno parse/gen live under `tools/zmk-yaml/` (see that directory's README). Run `just sync` to regenerate both boards from YAML into `config/*.keymap`, or `just gen` to preview under `tools/zmk-yaml/out/`.

## Repository Structure

```
.
├── config/
│   ├── west.yml                  # Cormoran ZMK fork + vendor shield module
│   ├── eyelash_sofle.keymap      # Keymap (devicetree, generated from YAML)
│   ├── eyelash_sofle.conf        # Hardware Kconfig (sleep, encoder, RGB, pointing)
│   ├── lily58.keymap             # Silakka54 keymap (lily58 shield), built
│   └── lily58.conf               # Silakka54 Kconfig (pointing)
├── tools/zmk-yaml/keymaps/       # Source YAML (common.yaml, eyelash_sofle.yaml, lily58.yaml)
├── build.yaml                    # sofle left/right, lily58 left/right, settings_reset
├── Justfile
├── fetch-firmware.sh
└── .github/workflows/build.yml   # zmkfirmware build-user-config @v0.3.0
```

## Keymap

64 positions. Rows 0–3 are 6 + hat + 6. The bottom row is encoder click, five left thumbs, hat click, five right thumbs.

Home-row holds: `u_mt` and `u_lt_hr` are both `balanced`, 250 ms, 120 ms prior-idle (hold if other key pressed+released while held; alone timeout still hold). `u_lt` (thumbs) is `tap-preferred`, 250 ms, 120 ms prior-idle. G and H are plain. The outer Shift and Ctrl keys stay. The outer right column, top to bottom, is `-` `=` `'` `\` on Base and Tap. Both boards.

| Finger | Left | Right | Hold |
|---|---|---|---|
| Pinky | A | ; | GUI |
| Ring | S | L | WM layer (`u_lt_hr`) on S; `RALT` on L |
| Middle | D | K | Shift |
| Index | F | J | Ctrl |

Thumbs, left outer to inner, then right inner to outer:

| Left | Right |
|---|---|
| spare (`&none`) | Enter, hold Sym |
| spare (`&none`, Silakka54 parity) | Backspace |
| Esc, hold Sym | Delete, hold Fun |
| Space, hold Nav | Eyelash layer 1 |
| Tab, hold Tmux | Eyelash layer 2 |

### Layers

| Index | Name | Purpose |
|---|---|---|
| 0 | Base | QWERTY, home-row mods (WM on S, RALT on L), thumb holds above |
| 1 | Tap | Same letters, no hold-taps. Double-tap Esc returns to Base |
| 2 | Button | Clipboard and mouse buttons. Hold `/` |
| 3 | WM | Paneru `Ctrl+Alt` shortcuts (`LC(LA(...))`) on physical right-hand keys (`H/J/K/L`, `Y/U/I`, `B/M/.`, `;`) + `1–0` on num row; `D`/outer Shift send `LSHFT`; `F` enters `ALT` (`u_alt_layer`); `Space` enters `NAV` + `LALT` (`u_nav_alt`). Hold S |
| 4 | Sym | Minimal 12-key coding symbols (`! = + # % &` on left, `- ( ) _ < > \|` on right). Hold Esc or Enter |
| 5 | Fun | F-keys on left; media, Bluetooth, USB/BLE output, bootloader, and `studio_unlock` on right. Hold Delete |
| 6 | Nav | Arrows (HJKL); `[ ]` on U/I; HOME / PgDn / PgUp / END on B/N/M/.; direct GASC on left home row (`A/S/D/F`); Alt+Down/Up pages. Hold Space (or S then Space) |
| 7 | Tmux | tmux-style pane/tab actions (Ctrl-b prefix). Hold Tab |
| 8 | TmuxS | Shift-held TMUX actions (split down / close pane). Hold D on TMUX, or D then Tab hold |
| 9 | Alt | Pure `LALT` overlay (`&u_alt_layer`) with plain right-hand keys + thumbs and `LGUI`/`LSHFT` on `A`/`D`. Hold S then F |
| 10 | Eye1 | Vendor lower layer (Sofle): F-keys, mouse buttons, RGB. Outer right thumb |
| 11 | Eye2 | Vendor adjust layer (Sofle): Bluetooth, USB/BLE, `studio_unlock`, reset, bootloader. Outermost right thumb |

The hat sends arrows on Base and Tap, and mouse movement on Eye1 and Eye2. Encoder click is mute; encoder rotation is volume.

Clipboard macros send Ctrl. TMUX macros send the Ctrl-b prefix as its own tap, then the action key, so they follow tmux defaults. Right hand: H/J/K/L move pane focus left/down/up/right (`C-b` then arrows); Y splits right (`C-b %`); I opens a new tab (`C-b c`); B zooms the pane (`C-b z`); N/M go to the next/previous tab (`C-b n`/`C-b p`). TMUX_S entry is order-independent: while TMUX is held, home-row D (the Base LSHFT hold) momentarily activates TMUX_S and does not emit host Shift; holding D first and then holding Tab enters the same TMUX_S state (Base Tab is a Shift-aware morph: unshifted hold → TMUX, shifted hold → TMUX_S with explicit Shift masked). On TMUX_S, Y splits down (`C-b "`) and I closes the pane (`C-b x`). Base D held + Tab *tap* still sends Shift+Tab.

On the Nav layer, the left home row (`A/S/D/F`) is direct GASC (`LGUI`/`LALT`/`LSHFT`/`LCTRL`) with zero hold-tap delay. The Down and Up keys (home row J/K positions) send PgDn and PgUp while `S` (`LALT`) is held (the `u_down_pg`/`u_up_pg` mod-morphs; Alt itself is not sent). Without Alt they are plain Down and Up.

## Build

GitHub Actions builds five UF2s: `eyelash_sofle_left`, `eyelash_sofle_right`, `lily58_left`, `lily58_right` (Silakka54), and `settings_reset`. Studio is on the left half only on both boards; locking is off on the Sofle and on (default) on the Silakka54, unlocked from its Fun layer (`num` row `1`).

```
just sync           # regenerate config/*.keymap from tools/zmk-yaml/keymaps/*.yaml
just fetch
just flash-left     # Mac path: /Volumes/NICENANO
just flash-right
```

On Linux the bootloader drive is `/run/media/$USER/NICENANO`, not `/Volumes/NICENANO`. Flash `settings_reset` on the right half, then the right firmware, then the same pair on the left. The `NICENANO` drive is write-only. Keep a copy of the vendor Actions artifact if you want their stock firmware back.

`just parse` and `just draw` read `config/eyelash_sofle.keymap` with `keymap-config.yaml`. The trainer (`just trainer-gen`, `trainer/tools/gen_board_eyelash.py`) also reads `config/eyelash_sofle.keymap` and writes `trainer/boards/eyelash-sofle.json`.
