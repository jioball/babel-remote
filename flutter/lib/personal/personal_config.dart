import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// The one route this build is made for. Override at build time with
/// `--dart-define=BABEL_HOST=host:port` without touching the UI.
const String kPersonalHostId = String.fromEnvironment(
  'BABEL_HOST',
  defaultValue: '100.82.216.64:31128',
);
const String kPersonalHostName = String.fromEnvironment(
  'BABEL_NAME',
  defaultValue: 'Babel',
);
const String kPersonalDefaultsVersion = 'babel-remote-defaults-v2';

/// Personal tuning applied once to the Babel peer, after which RustDesk's own
/// controls (and the user's changes) remain authoritative.
///
/// The phone config that prompted this had saved the direct IP peer as
/// `original`/`low`, which makes a 1920-wide desktop tiny or soft on a phone.
/// These defaults favour a readable adaptive canvas, a usable pointer and a
/// smoother target frame rate on the private Tailscale link.
Future<bool> applyPersonalDefaultsIfNeeded(
    SessionID sessionId, String peerId) async {
  if (!isIOS || peerId != kPersonalHostId) return false;
  if (bind.mainGetLocalOption(key: kPersonalDefaultsVersion) == 'Y') {
    return false;
  }
  try {
    // Do the local-input defaults first: FfiModel reads them during the
    // handshake, before the slower session-option round trips finish.
    await bind.mainSetLocalOption(key: kOptionTouchMode, value: 'Y');
    await bind.mainSetLocalOption(key: kOptionShowVirtualMouse, value: 'Y');
    await bind.sessionSetViewStyle(sessionId: sessionId, value: 'adaptive');
    await bind.sessionSetImageQuality(sessionId: sessionId, value: 'balanced');
    await bind.sessionSetTrackpadSpeed(sessionId: sessionId, value: 140);
    await bind.sessionSetCustomFps(sessionId: sessionId, fps: 60);
    if (!bind.sessionGetToggleOptionSync(
        sessionId: sessionId, arg: 'show-remote-cursor')) {
      await bind.sessionToggleOption(
          sessionId: sessionId, value: 'show-remote-cursor');
    }
    if (!bind.sessionGetToggleOptionSync(
        sessionId: sessionId, arg: 'show-my-cursor')) {
      await bind.sessionToggleOption(
          sessionId: sessionId, value: 'show-my-cursor');
    }
    // RustDesk writes touch-mode='N' during startup before the first session,
    // so a mere fallback in FfiModel can never turn it on for a fresh install.
    // The switch is a local option: Y enables the relative touch pointer. The
    // user can still turn it off in the pointer sheet; their Y/N is preserved.
    await bind.mainSetLocalOption(key: kPersonalDefaultsVersion, value: 'Y');
    return true;
  } catch (e) {
    debugPrint('Babel Remote defaults were not applied: $e');
    return false;
  }
}
