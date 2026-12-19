# Babel Remote — personal iOS fork

This is a thin personal fork of [RustDesk](https://github.com/rustdesk/rustdesk) at upstream snapshot
`e52d5a3` (`1.5.5+73`). It keeps RustDesk's Rust core, FFI bridge and remote-session stack; the current
changes are Dart UI/behaviour plus the unsigned iOS build. The public mirror is
[jioball/babel-remote](https://github.com/jioball/babel-remote).

License: AGPL-3.0, inherited from RustDesk. This private/personal build is source-available under the same
license; the repository includes upstream's `LICENCE` and source.

## What changed for Sam

### 1. Single-host launcher instead of the generic home

`flutter/lib/personal/personal_home_page.dart` replaces the mobile tabbed home on iOS only. The v0.2.0
**Lamp-lit ink** redesign makes it a calm utility launcher instead of a landing page:

- matte warm ink (`#14110E`) with one raised host card (`#1E1914`, hairline `rgba(244,226,201,.12)`);
- small arch mark + sentence-case **Babel Remote** header and quiet 44pt settings gear;
- one calm **Babel** card: ~32pt title, `Windows desktop · 100.82.216.64:31128`, one plain status line;
- one amber **Connect to Babel** action in the bottom thumb zone (54pt), with press scale/darker fill,
  in-place `Connecting to Babel…` label, and an inline error/Try again state;
- one quiet factual password line beneath it, changing when the saved-password flag is observed;
- **Files** and **Field guide** as two quiet neutral rows (no amber wallpaper);
- Field guide as a real gesture/key/clipboard reference sheet.

The palette is one identity, not a light/dark theme system: ink `#14110E`, surface `#1E1914`, text
`#F3ECDF`, muted `#A79C8C`, amber `#E8A24A`, pressed `#C9822C`, ink-on-amber `#1E1508`, error `#D06A52`.
Amber is reserved for the beacon/primary action/active state. Entrance is 240ms rise/fade; press is
90–110ms; the beacon breathes only while connecting; Reduce Motion disables the breathing and shortens
the entrance. System type only.

Host defaults are compile-time overridable:

```bash
flutter build ipa --release --no-codesign \
  --dart-define=BABEL_HOST=100.82.216.64:31128 \
  --dart-define=BABEL_NAME=Babel
```

The app identity is `com.samuel.babelremote`, display name **Babel Remote**, so it can coexist with the
official App Store RustDesk.

### 2. One-time password, then one tap

- The iOS password dialog now defaults **Remember password** to on for a new session.
- RustDesk's native peer config stores the credential on the phone after the first success.
- The amber action always says `Connect to Babel`; the quiet line beneath changes to
  `Password saved on this iPhone` once the saved-password flag is observed. Reopening the app updates it.
- No password is baked into the source, repo, or built IPA.

### 3. Touch and pointer defaults

- On iOS, a fresh install starts in **Touch mode** instead of direct mouse mode.
- The floating pointer (virtual mouse) starts visible on iOS; explicit user choices (`Y`/`N` in local
  options) still win on later runs.
- First connection to Babel applies a one-time profile, recorded under
  `babel-remote-defaults-v2` (v1 was the preview profile) so later manual changes are never overwritten:
  - view style **adaptive**;
  - image quality **balanced**;
  - trackpad speed **140** (from 100);
  - target **60 fps**;
  - **show remote cursor** and **show my cursor** enabled;
  - local `touch-mode='Y'` and `show-virtual-mouse='Y'` written explicitly before the handshake
    (RustDesk startup otherwise writes `touch-mode='N'` before the fallback could see it).

This directly reverses the official app's saved direct-peer profile (`original` / `low` / 30 fps / cursor
off). Change any of them from the session overflow → Display settings if you prefer something else.

### 4. Session HUD, larger keys, direct clipboard

The iOS session (`remote_page.dart`) uses warm ink letterbox `#0F0C0A` and a 64pt matte HUD `#14110E`.
The toolbar hierarchy is now:

- **At most three direct primaries + overflow:** pointer/touch mode, keyboard, clipboard paste, then `…`.
- Inactive icons are neutral warm grey. Only the active mode gets an amber filled pill: Touch mode is lit
  by default; the keyboard button lights while the soft keyboard is open. Clipboard paste stays neutral.
- **Pointer button** opens the gesture/pointer sheet (touch vs mouse, virtual-pointer controls).
- **Paste button** reads the iPhone clipboard and sends it to the remote cursor via `sessionInputString`.
- **Disconnect** is separated on the left, neutral, and asks `Disconnect from Babel?` with Stay /
  Disconnect confirmation before closing.
- **`…` overflow** now includes `Fit width`, `Fit desktop`, `Actual size (100%)`, Chat, Display settings
  (view/quality/codec/cursors/lock canvas/audio/privacy), Reset canvas and RustDesk's normal controls.
  Fit width uses the custom scale percent computed from canvas width ÷ remote display width; Fit desktop
  uses adaptive; Actual size uses original/100%.
- Adaptive already chooses `min(canvasWidth/displayWidth, canvasHeight/displayHeight)`, so on a portrait
  phone with a landscape desktop the first-run default is width-limited (fit-width automatically).
- Collapse chevron remains on the right; the expand FAB uses amber `#E8A24A` / ink `#1E1508`.

The modifier key rail (`_KeyHelpToolsState`) is now:

- a thumb-reachable floating rail above the session HUD instead of a tiny wrapped block at the top;
- horizontally scrollable, with 44pt-high chips and 14px type;
- active keys in amber with dark ink text; other keys on warm raised ink `#1E1914`;
- includes **Ctrl/Alt/Shift/Win, Fn, Esc, Tab, Home, End, Ins, Del, PgUp, PgDn, arrows, Enter** and
  shortcuts **A/C/V/X/Z/S** (Cmd variants on macOS peers);
- pin icon still pins it; **More** toggles the extended keys. Gesture/pointer sheet uses the same HUD palette
  and larger gesture captions.

The rebuilt toolbar remains compatible with the existing Android-only actions; the new paste button is
iOS-only. Touch default changes are gated to iOS so desktop/Android behaviour is untouched.

## Build

CI is `.github/workflows/personal-ios.yml`:

1. `bridge`: Ubuntu 22.04, Flutter 3.22.3, generates `flutter_rust_bridge` sources from `src/flutter_ffi.rs`.
2. `ios`: `macos-15`, Flutter 3.24.5, vcpkg `arm64-ios` dependencies (including FFmpeg), Rust 1.75
   `aarch64-apple-ios` static library with `flutter,hwcodec`, Flutter release app, manual unsigned zip.

Triggers: `workflow_dispatch` and tags matching `personal-v*`. Upstream's own workflows are intentionally
disabled on the personal repo so a push does not start the whole RustDesk build matrix.

Output artifact: **`BabelRemote-unsigned-ipa`** → `BabelRemote-unsigned.ipa`.

The generated bridge files are gitignored and restored from the bridge job; do not commit them. Local
analysis used the same bridge artifact plus Flutter 3.24.5. Before the first CI run, `flutter analyze`
reported 0 errors; after these changes it still reports 0 errors and the same 4 pre-existing unrelated
warnings (unused import in `common.dart`, three unnecessary `!` in `file_manager_page.dart`).

## Install / update in LiveContainer

The signed LiveContainer on `DeathstarXVI` accepts unsigned guest IPAs. Once the IPA is reachable at an
HTTPS URL (e.g. GitHub release asset):

```text
livecontainer://install?url=<url-encoded-direct-IPA-URL>
```

Opening that URL on the phone imports it. For this brand-new bundle id there is no existing installed
folder, so no Replace prompt should be needed. After install, launch **Babel Remote** from LiveContainer.

Do not import the App Store `rustdesk-official.ipa` here: it is FairPlay-encrypted and is not a runnable
modified client. Only the CI `BabelRemote-unsigned.ipa` is the deliverable.

## First-run checklist

1. Confirm Tailscale on the iPhone is connected.
2. Open Babel Remote and tap **Connect to Babel**.
3. Enter Babel's RustDesk permanent password; leave **Remember password** checked.
4. Disconnect/return home; the quiet line should now read **Password saved on this iPhone**.
5. On later launches one tap goes straight to the session.

If the PC's direct port or Tailscale address changes, rebuild with the `--dart-define` flags above (or edit
the defaults in `personal_config.dart`). No other peer IDs/relay accounts are required.

## Reverse direction

RustDesk iOS is client-only, so "PC controls iPhone using this fork" is not provided here. See
[`../phone-deck/README.md`](../phone-deck/README.md) for the separate WDA-over-Tailscale Phone Deck.

## Known limits / work still open

- The final source build `974c93a` (tag/release `personal-v0.1.0`) is compiled, installed and live-tested on
  the iPhone; see the verification record below.
- The `Field guide` copy is English-only and informal; RustDesk's upstream translation strings are untouched.
- A one-time defaults reset is not exposed as a button. Clear local option `babel-remote-defaults-v2` (or
  adjust in RustDesk's session options) to let the profile apply again.
- App icon replacement is a full-bleed raster; no Icon Composer layered icon/tinted variants.

## Verification record (2026-12-18 – 19)

This is real-device evidence, not just a green compile:

- CI run **50372482053** (source `3127b64`) completed both jobs on macOS arm64 and produced
  `BabelRemote-unsigned.ipa` (27,072,689 bytes), 21/21 Mach-O images FairPlay-free (`cryptid=0`), no main
  `_CodeSignature`, display name **Babel Remote**.
- The first build still had upstream's `com.carriez.flutterHbb` in Info.plist because
  `Runner.xcodeproj/project.pbxproj` had not been staged into the snapshot commit. Fixed in `371d65a`;
  source hash then confirmed. A second on-device finding: `CupertinoIcons` glyphs were missing (`?` boxes)
  because `cupertino_icons` was not a dependency. Source now uses bundled Material rounded glyphs only.
- For immediate testing, the successful artifact was patched **in-package only** (no executable/Dart code
  changed): Info.plist bundle id → `com.samuel.babelremote`; MIT `cupertino_icons 1.0.8` font + manifest
  entry + LICENSE included. Published as `personal-v0.1.0-preview` asset; SHA-256
  `D4BE29F5BBCB76239E3456FB4F44A47E7DF0A78D9CF516891D87A2471E9894AC` (27,297,399 bytes).
- Installed into LiveContainer on `DeathstarXVI`; LC metadata reports guest bundle id
  `com.samuel.babelremote` and data container `B2E6988D-48A0-4B05-804F-6454E95A80FD`.
- On-device fixed launcher captured read-only at `artifacts/babel-remote-home-fixed.png` (icons all render).
- First real connection succeeded with the saved permanent password. Guest config pulled over USB then
  showed: saved password blob present (not reproduced); `show-remote-cursor=true`, `show-my-cursor=true`,
  `view_style=adaptive`, `image_quality=balanced`, `trackpad-speed=140`, `custom-fps=60`.
- Returned to launcher: button is **Connect to Babel**, copy says **Password saved on this iPhone. One tap
  from now.**, Password checklist is green. Captured at `artifacts/babel-remote-remembered.png`.
- Owner tapped **Connect to Babel** once; desktop connected with **no password prompt**, stayed open, and
  owner exited normally. One-tap reconnect is confirmed.
- On-device config also revealed `touch-mode='N'` was written by RustDesk startup before our fallback read
  it. Source `974c93a` changes the one-time profile to v2: it explicitly writes local `touch-mode='Y'` and
  `show-virtual-mouse='Y'` before the session handshake, and applies the adaptive view style live.
- GitHub-hosted runner connectivity to GitHub was intermittent during rebuild attempts (connection refused /
  TLS EOF cloning submodules and cargo git deps, plus a cached-SDK double-patch error). CI now retries
  submodule fetches and bridge codegen/cargo, and applies the Flutter SDK patch idempotently.
- **Final CI build:** run **50384527114** at `974c93a` completed **success** (bridge generation, macOS arm64
  Rust + Flutter build, upload and automatic GitHub release). Asset `BabelRemote-unsigned.ipa` in release
  `personal-v0.1.0`: **27,073,361 bytes**, SHA-256
  `96EC89CBC74D55D411DD6B593ACDE6C2B4390E53F9A7296C32979CB0BF27333A`, bundle id
  `com.samuel.babelremote`, display name **Babel Remote**, 1.5.5 build 73, 21/21 Mach-O images unencrypted,
  no main `_CodeSignature`. This is a clean source build, no in-package patches.
- **Final install:** via PhoneDeck/WDA over the LAN route to `http://192.168.4.24:8800/BabelRemote.ipa`.
  LiveContainer's URL download first failed because its sandbox `/tmp` was unexpectedly a 164-byte regular
  file containing a downloaded HTML page rather than a directory; this is a LiveContainer container problem,
  not Babel Remote. It was evidenced to `artifacts/livecontainer-corrupt-tmp-evidence.html`, removed over
  USB House Arrest and recreated as a directory (`tools/repair_lc_tmp.py`). The same URL install then
  downloaded, showed the existing-bundle prompt, and **Replace** completed. The final guest has 191 files
  (preview-patched build had 193: font + license); installation timestamp 2026-12-19 05:22:30; the data UUID
  stayed `B2E6988D-48A0-4B05-804F-6454E95A80FD`, so the saved password survived.
- Launched final build from LiveContainer; it renders the Material icon set and remembered state. Captured
  `artifacts/babel-remote-final-home.png` and `artifacts/phone-deck-live.png`.
- **Final one-tap + Touch-mode verification:** tapped **Connect to Babel** once; connected with no password
  prompt. Guest config after the session showed local options `touch-mode='Y'`, `show-virtual-mouse='Y'`,
  v2 marker `'Y'`, and peer settings adaptive / balanced / trackpad 140 / both cursors / custom-fps 60 with
  saved password present. Screenshot `artifacts/babel-remote-final-session.png` shows the remote stream,
  the amber HUD with the touch-hand icon, and the grey floating virtual mouse in the centre. The wide
  desktop is fitted inside the portrait phone, so black bars above/below are expected for the ultrawide
  aspect ratio. Disconnected with X + OK and returned to **Connect to Babel / Password saved**.
- PhoneDeck's live console was used for typing into the URL field, tapping OK/Replace, launching the app,
  connecting and disconnecting — all through WDA over the network; USB was used only for read-only config
  checks and the LiveContainer `/tmp` repair.

### v0.2.2 — Lamp-lit ink redesign verification (2026-12-19)

- **Clean tagged build:** [CI run 50492687007](https://github.com/jioball/babel-remote/actions/runs/50492687007)
  at commit `4e25052`, tag/release **`personal-v0.2.2`**, completed **success**. The downloaded
  `BabelRemote-unsigned.ipa` is **27,069,290 bytes**, SHA-256
  `CCF8AD02A4B8BF4C48D157C7A6AE12C72BA0D0E202D551D5DD290125A5586DE7`; identity
  `com.samuel.babelremote` / **Babel Remote** / 1.5.5+73; 21/21 Mach-O unencrypted, no main signature.
- Installed through PhoneDeck → WDA → LiveContainer URL import → Replace. USB pull after install: 191 files,
  install timestamp 2026-12-19 13:51:29, data UUID still `B2E6988D-48A0-4B05-804F-6454E95A80FD`, guest
  Runner hash `E5048C8737428A0FBE7CBF91B24EB146F07EFA990C664DB32140BAA6ACE7BBBA`. Saved password retained.
- **Home verified on device:** warm matte ink; small arch + sentence-case wordmark + neutral gear; one calm
  Babel card with left-aligned amber dot/status; two quiet neutral rows; amber 54pt Connect action in the
  bottom thumb zone; one muted saved-password line. Screenshot `artifacts/babel-remote-v022-home.png`.
- **One tap verified on final build:** tapped Connect once, reached Babel without a password prompt.
  Session screenshot `artifacts/babel-remote-v022-session.png` shows warm letterbox/bar, an **opaque amber
  filled pill only on the active Touch mode** with dark ink glyph, neutral clipboard/keyboard/overflow icons,
  separated neutral Disconnect, and collapse chevron. Focused observations:
  - v0.2.0's first device screenshot caught status text centred away from its dot; fixed to a plain
    left-aligned text.
  - v0.2.1's device screenshot showed `IconButton.styleFrom(backgroundColor:)` did not paint the active
    fill in this Material configuration (dark-ink glyph on ink background). v0.2.2 uses explicit
    `Material(color: amber) + InkWell + 44pt Icon`; screenshot confirms a visible amber pill.
  - v0.2.1's device disconnect test exposed a second stock confirmation after the custom warm one. v0.2.2
    calls `closeConnection()` directly after confirming; tested: X opens the single
    `Disconnect from Babel?` sheet (Stay / terracotta Disconnect, screenshot
    `artifacts/babel-remote-v022-disconnect.png`), Disconnect returns straight home with no second dialog.
- Overflow verified on device: `Fit width`, `Fit desktop`, `Actual size (100%)`, `Chat`,
  `Display settings`, OS password/clipboard keystrokes, Reset canvas, session controls all appear; selected
  Fit desktop and the menu closed. The stock overflow sheet keeps RustDesk's default Material accent on a
  couple of secondary icons; our HUD/dialog palette is warm.
- The first v0.2.0/v0.2.1 pre-releases were intermediate builds used to catch the issues above and were
  removed from GitHub; **v0.2.2 is the final Lamp-lit ink build**.

### Phone Deck — Lamp-lit ink reset (2026-12-19)

- Rebuilt `phone-deck/public/index.html`, `style.css`, `app.js` as a warm-ink live mirror console: no teal
  gradient, giant title, decorative card frame/bezel, rainbow app tiles, forever-fps badge or marketing
  footer. Live phone fills height; top strip has arch + small Phone Deck + device/OS + WDA chip.
- Single hairline rail: Type first (auto-grow draft, Send → Sending…, draft preserved on failure), 2×2
  Quick controls (Home, Pause/Resume active amber, Refresh frame, Keyboard focuses Type), Apps = four
  persistent recents + searchable All apps popover, Session log = bottom disclosure.
- Honest status: `Live preview · frame 0.3s ago` / `Paused — last frame 06:02:07`; ripple 200ms and inline
  action results. Type scale exactly 12/13/14/16/18px; web targets ≥40px, primary Send/Quick 40–44px.
- Playwright mock passed at 1280×800 (rail fits exactly, no scroll) and 390px (no horizontal overflow):
  typing + forced-failure draft, Home, Pause→Resume, Refresh frame while paused, focus shortcut, apps
  search + launch/recents, log disclosure, mirror tap/ripple. `design_audit` reports only medium
  spacing-grid heuristics, no contrast failures. Final live evidence:
  `artifacts/phone-deck-live.png`; mock preview: `artifacts/phone-deck-preview.png`.
