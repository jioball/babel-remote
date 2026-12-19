import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/mobile/pages/settings_page.dart';
import 'package:flutter_hbb/personal/personal_config.dart';

/// Lamp-lit ink: one warm matte surface, one amber lamp, one primary action.
///
/// The launcher answers two questions at a glance: what is my desk, and can I
/// reach it with one thumb? Everything else lives behind a quiet row or gear.
class PersonalHomePage extends StatefulWidget {
  const PersonalHomePage({Key? key}) : super(key: key);

  @override
  State<PersonalHomePage> createState() => _PersonalHomePageState();
}

class _PersonalHomePageState extends State<PersonalHomePage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  bool _passwordSaved = false;
  bool _connecting = false;
  String? _error;
  late final AnimationController _beacon;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _beacon = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    unawaited(_refreshPasswordState());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _beacon.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_connecting) unawaited(_refreshPasswordState());
    }
  }

  Future<void> _refreshPasswordState() async {
    try {
      final saved = await bind.mainPeerHasPassword(id: kPersonalHostId);
      if (!mounted || saved == _passwordSaved) return;
      setState(() => _passwordSaved = saved);
    } catch (e) {
      debugPrint('Babel Remote: could not read saved-password state: $e');
    }
  }

  Future<void> _connectToDesktop() async {
    if (_connecting) return;
    HapticFeedback.lightImpact();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    setState(() {
      _connecting = true;
      _error = null;
    });
    if (!reduceMotion) _beacon.repeat(reverse: true);
    try {
      // Connection starts immediately, in parallel with the short press and
      // beacon animation. Animation never gates the relay lookup.
      await connect(context, kPersonalHostId);
      if (!reduceMotion) {
        await Future<void>.delayed(const Duration(milliseconds: 450));
      }
    } catch (e) {
      debugPrint('Babel Remote: connect failed: $e');
      if (mounted) {
        setState(() => _error = 'Could not open the private link. Try again.');
      }
    } finally {
      _beacon.stop();
      _beacon.value = 0;
      if (mounted) setState(() => _connecting = false);
      unawaited(Future<void>.delayed(
        const Duration(milliseconds: 800),
        _refreshPasswordState,
      ));
    }
  }

  void _openFiles() {
    HapticFeedback.selectionClick();
    connect(context, kPersonalHostId, isFileTransfer: true);
    unawaited(Future<void>.delayed(
      const Duration(milliseconds: 800),
      _refreshPasswordState,
    ));
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) => SettingsPage(),
    ));
  }

  void _openFieldGuide() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => const _FieldGuideSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final entrance = reduceMotion
        ? const Duration(milliseconds: 1)
        : const Duration(milliseconds: 240);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _Palette.ink,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _Palette.ink,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 28,
                    maxWidth: 600,
                  ),
                  child: IntrinsicHeight(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: entrance,
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double value, Widget? child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 8 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _TopBar(
                            beacon: _beacon,
                            connecting: _connecting,
                            onSettings: _openSettings,
                          ),
                          const SizedBox(height: 32),
                          _HostCard(connecting: _connecting),
                          const SizedBox(height: 18),
                          _QuietActions(
                            onFiles: _openFiles,
                            onFieldGuide: _openFieldGuide,
                          ),
                          const Spacer(),
                          const SizedBox(height: 28),
                          if (_error != null) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1.5),
                                    child: Icon(
                                      Icons.error_outline_rounded,
                                      color: _Palette.error,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: _Palette.error,
                                        fontSize: 13,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          _PrimaryAction(
                            busy: _connecting,
                            label: _connecting
                                ? 'Connecting to Babel…'
                                : _error != null
                                    ? 'Try again'
                                    : 'Connect to Babel',
                            onTap: _connectToDesktop,
                          ),
                          const SizedBox(height: 11),
                          _SavedLine(passwordSaved: _passwordSaved),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Single identity tokens. Warm matte ink, with amber emitted only by the
/// primary action, an active mode, or the private-link lamp.
class _Palette {
  static const Color ink = Color(0xFF14110E);
  static const Color surface = Color(0xFF1E1914);
  static const Color hairline = Color(0x1FF4E2C9);
  static const Color text = Color(0xFFF3ECDF);
  static const Color muted = Color(0xFFA79C8C);
  static const Color amber = Color(0xFFE8A24A);
  static const Color amberPressed = Color(0xFFC9822C);
  static const Color inkOnAmber = Color(0xFF1E1508);
  static const Color error = Color(0xFFD06A52);
}

class _ArchMarkPainter extends CustomPainter {
  final Color color;
  final Color dotColor;

  const _ArchMarkPainter({required this.color, required this.dotColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.115
      ..strokeCap = StrokeCap.round;
    final radius = w * 0.27;
    final center = Offset(w * 0.5, h * 0.47);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.141592653589793,
      3.141592653589793,
      false,
      stroke,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx - radius, h * 0.82),
      stroke,
    );
    canvas.drawLine(
      Offset(center.dx + radius, center.dy),
      Offset(center.dx + radius, h * 0.82),
      stroke,
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.67),
      w * 0.065,
      Paint()..color = dotColor,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dotColor != dotColor;
}

class _TopBar extends StatelessWidget {
  final Animation<double> beacon;
  final bool connecting;
  final VoidCallback onSettings;

  const _TopBar({
    required this.beacon,
    required this.connecting,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        AnimatedBuilder(
          animation: beacon,
          builder: (BuildContext context, Widget? child) {
            final dotColor = connecting
                ? _Palette.amber.withOpacity(0.32 + 0.68 * beacon.value)
                : _Palette.amber;
            return SizedBox(
              width: 32,
              height: 32,
              child: CustomPaint(
                painter: _ArchMarkPainter(
                  color: _Palette.amber,
                  dotColor: dotColor,
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Babel Remote',
            style: TextStyle(
              color: _Palette.text,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: onSettings,
          icon: const Icon(Icons.settings_rounded, color: _Palette.muted),
          iconSize: 22,
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

class _HostCard extends StatelessWidget {
  final bool connecting;

  const _HostCard({required this.connecting});

  @override
  Widget build(BuildContext context) {
    final statusColor = connecting ? _Palette.amberPressed : _Palette.amber;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 21, 22, 23),
      decoration: BoxDecoration(
        color: _Palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _Palette.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    connecting
                        ? 'Opening the private link…'
                        : 'Private link ready',
                    key: ValueKey<bool>(connecting),
                    style: const TextStyle(
                      color: _Palette.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          const Text(
            kPersonalHostName,
            style: TextStyle(
              color: _Palette.text,
              fontSize: 32,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.6,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Windows desktop · $kPersonalHostId',
            style: TextStyle(
              color: _Palette.muted,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuietActions extends StatelessWidget {
  final VoidCallback onFiles;
  final VoidCallback onFieldGuide;

  const _QuietActions({required this.onFiles, required this.onFieldGuide});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _QuietRow(
          icon: Icons.folder_rounded,
          title: 'Files',
          subtitle: 'Send or fetch files',
          onTap: onFiles,
        ),
        const Divider(
            height: 1, thickness: 1, color: _Palette.hairline, indent: 46),
        _QuietRow(
          icon: Icons.menu_book_rounded,
          title: 'Field guide',
          subtitle: 'Gestures and touch',
          onTap: onFieldGuide,
        ),
      ],
    );
  }
}

class _QuietRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuietRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: _Palette.text.withOpacity(0.05),
        highlightColor: _Palette.text.withOpacity(0.035),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 34,
                  child: Icon(icon, color: _Palette.muted, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: const TextStyle(
                          color: _Palette.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: _Palette.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: _Palette.muted, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The one amber event. Press is immediate (scale + darker fill); connection
/// starts in parallel and the label changes meaning in place.
class _PrimaryAction extends StatefulWidget {
  final bool busy;
  final String label;
  final VoidCallback onTap;

  const _PrimaryAction({
    required this.busy,
    required this.label,
    required this.onTap,
  });

  @override
  State<_PrimaryAction> createState() => _PrimaryActionState();
}

class _PrimaryActionState extends State<_PrimaryAction> {
  bool _down = false;

  void _setDown(bool down) {
    if (_down == down || widget.busy) return;
    setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.busy;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: AnimatedScale(
        scale: _down ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _setDown(true) : null,
          onTapUp: enabled ? (_) => _setDown(false) : null,
          onTapCancel: enabled ? () => _setDown(false) : null,
          onTap: enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 19),
            decoration: BoxDecoration(
              color: _down ? _Palette.amberPressed : _Palette.amber,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.label,
                    style: const TextStyle(
                      color: _Palette.inkOnAmber,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded,
                    color: _Palette.inkOnAmber, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedLine extends StatelessWidget {
  final bool passwordSaved;

  const _SavedLine({required this.passwordSaved});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          passwordSaved ? Icons.check_circle_rounded : Icons.lock_rounded,
          color: _Palette.muted,
          size: 14,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            passwordSaved
                ? 'Password saved on this iPhone'
                : 'Password asked once, then remembered here',
            style: const TextStyle(
              color: _Palette.muted,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldGuideSheet extends StatelessWidget {
  const _FieldGuideSheet();

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.86;
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: _Palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: _Palette.hairline),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 11, 22, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _Palette.muted.withOpacity(0.38),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Field guide',
                      style: TextStyle(
                        color: _Palette.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon:
                        const Icon(Icons.close_rounded, color: _Palette.muted),
                    constraints:
                        const BoxConstraints.tightFor(width: 44, height: 44),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const Text(
                'Touch, keys and clipboard at a glance.',
                style: TextStyle(
                  color: _Palette.muted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              const _GuideSectionTitle(text: 'Touch & pointer'),
              const _GuideRow(
                icon: Icons.touch_app_rounded,
                title: 'One-finger tap · left click',
                body:
                    'Long press is right-click. Drag with one finger to drag. Pinch or use two fingers to move around the canvas.',
              ),
              const _GuideRow(
                icon: Icons.control_point_rounded,
                title: 'Floating pointer',
                body:
                    'Touch mode is the default. Use the floating pointer for fine movement, its arrows to scroll, and its buttons for left, right and drag.',
              ),
              const _GuideRow(
                icon: Icons.tune_rounded,
                title: 'Switch pointer modes',
                body:
                    'Tap the pointer icon in the session bar to switch between Touch mode and Mouse mode, and to resize the floating pointer.',
              ),
              const SizedBox(height: 8),
              const _GuideSectionTitle(text: 'Keys & clipboard'),
              const _GuideRow(
                icon: Icons.keyboard_alt_rounded,
                title: 'Type with the iPhone keyboard',
                body:
                    'The keyboard button opens the keys page. A larger modifier rail appears above it with Ctrl, Alt, Shift, Win, Enter, arrows and everyday shortcuts. Pin it to keep it around.',
              ),
              const _GuideRow(
                icon: Icons.content_paste_rounded,
                title: 'Paste from your iPhone',
                body:
                    'The clipboard button in the session bar sends your copied text to the remote cursor as keystrokes.',
              ),
              const _GuideRow(
                icon: Icons.folder_copy_rounded,
                title: 'Files have their own door',
                body:
                    'Close the session and tap Files on the home screen to browse Babel and send or fetch files without sharing your clipboard.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideSectionTitle extends StatelessWidget {
  final String text;

  const _GuideSectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: _Palette.text,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _GuideRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, color: _Palette.muted, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: _Palette.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    color: _Palette.muted,
                    fontSize: 13.5,
                    height: 1.42,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
