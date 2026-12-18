import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/common.dart';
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
const String kPersonalDefaultsVersion = 'babel-remote-defaults-v1';

/// Personal tuning applied once to the Babel peer, after which RustDesk's own
/// controls (and the user's changes) remain authoritative.
///
/// The phone config that prompted this had saved the direct IP peer as
/// `original`/`low`, which makes a 1920-wide desktop tiny or soft on a phone.
/// These defaults favour a readable adaptive canvas, a usable pointer and a
/// smoother target frame rate on the private Tailscale link.
Future<void> applyPersonalDefaultsIfNeeded(
    SessionID sessionId, String peerId) async {
  if (!isIOS || peerId != kPersonalHostId) return;
  if (bind.mainGetLocalOption(key: kPersonalDefaultsVersion) == 'Y') return;
  try {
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
    await bind.mainSetLocalOption(key: kPersonalDefaultsVersion, value: 'Y');
  } catch (e) {
    debugPrint('Babel Remote defaults were not applied: $e');
  }
}
