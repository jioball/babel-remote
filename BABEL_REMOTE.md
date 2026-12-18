# Babel Remote — personal iOS fork

This is a thin personal fork of [RustDesk](https://github.com/rustdesk/rustdesk) at upstream snapshot
`e52d5a3` (`1.5.5+73`). It keeps RustDesk's Rust core, FFI bridge and remote-session stack; the current
changes are Dart UI/behaviour plus the unsigned iOS build. The public mirror is
[jioball/babel-remote](https://github.com/jioball/babel-remote).

License: AGPL-3.0, inherited from RustDesk. This private/personal build is source-available under the same
license; the repository includes upstream's `LICENCE` and source.

## What changed for Sam

### 1. Single-host launcher instead of the generic home

`flutter/lib/personal/personal_home_page.dart` replaces the mobile tabbed home on iOS only. It is a
warm-ink "Back at Babel." screen with:

- one primary **Connect to Babel** action (first run says **Set up & connect**);
- the saved private route `100.82.216.64:31128` and a "Tailscale direct" status badge;
- a **Files** tile that opens RustDesk file transfer directly to Babel, no ID entry;
- a **Field guide** bottom sheet covering touch, pointer, key rail, clipboard, and files;
- a status-aware password note and three-item one-tap checklist;
- a settings button to RustDesk's existing settings, so nothing advanced is lost.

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
- The home button changes from `Set up & connect` to `Connect to Babel` once the saved-password flag is
  observed. Reopening the app updates it.
- No password is baked into the source, repo, or built IPA.

### 3. Touch and pointer defaults

- On iOS, a fresh install starts in **Touch mode** instead of direct mouse mode.
- The floating pointer (virtual mouse) starts visible on iOS; explicit user choices (`Y`/`N` in local
  options) still win on later runs.
- First connection to Babel applies a one-time profile, recorded under
  `babel-remote-defaults-v1` so later manual changes are never overwritten:
  - view style **adaptive**;
  - image quality **balanced**;
  - trackpad speed **140** (from 100);
  - target **60 fps**;
  - **show remote cursor** and **show my cursor** enabled.

This directly reverses the official app's saved direct-peer profile (`original` / `low` / 30 fps / cursor
off). Change any of them in-session with the display/quality controls if you prefer something else.

### 4. Session HUD, larger keys, direct clipboard

The iOS session toolbar (`remote_page.dart`) is now a compact ink/amber HUD with tooltips and horizontal
scrolling on narrow phones. It keeps close, display, keyboard, pointer options, chat, overflow, collapse.
Two additions:

- **Paste button**: reads the iPhone clipboard and sends it to the remote cursor via
  `sessionInputString`, no need to open ⋯ → "Send clipboard keystrokes".
- **Touch/pointer button** in the toolbar opens the gesture/pointer sheet as before.

The modifier key rail (`_KeyHelpToolsState`) is now:

- a thumb-reachable floating rail above the session HUD instead of a tiny wrapped block at the top;
- horizontally scrollable, with 44pt-high chips and 14px type;
- active keys in amber with dark ink text; other keys on deep blue-green;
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
2. Open Babel Remote → **Set up & connect**.
3. Enter Babel's RustDesk permanent password; leave **Remember password** checked.
4. Disconnect/return home; the button should now read **Connect to Babel**.
5. On later launches one tap goes straight to the session.

If the PC's direct port or Tailscale address changes, rebuild with the `--dart-define` flags above (or edit
the defaults in `personal_config.dart`). No other peer IDs/relay accounts are required.

## Reverse direction

RustDesk iOS is client-only, so "PC controls iPhone using this fork" is not provided here. See
[`../phone-deck/README.md`](../phone-deck/README.md) for the separate WDA-over-Tailscale Phone Deck.

## Known limits / work still open

- End-to-end device compile/install/connect must be confirmed from the tagged CI run; this file is updated
  with evidence once that happens.
- The `Field guide` copy is English-only and informal; RustDesk's upstream translation strings are untouched.
- A one-time defaults reset is not exposed as a button. Clear local option `babel-remote-defaults-v1` (or
  adjust in RustDesk's session options) to let the profile apply again.
- App icon replacement is a full-bleed raster; no Icon Composer layered icon/tinted variants.
