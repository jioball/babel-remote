import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/mobile/pages/settings_page.dart';
import 'package:flutter_hbb/personal/personal_config.dart';

/// Babel Remote's entire launcher: one host, one primary action, and the two
/// things that otherwise hide inside a session (files and the control guide).
class PersonalHomePage extends StatefulWidget {
  const PersonalHomePage({Key? key}) : super(key: key);

  @override
  State<PersonalHomePage> createState() => _PersonalHomePageState();
}

class _PersonalHomePageState extends State<PersonalHomePage>
    with WidgetsBindingObserver {
  bool _passwordSaved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshPasswordState());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshPasswordState());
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

  void _connectToDesktop() {
    HapticFeedback.lightImpact();
    connect(context, kPersonalHostId);
    Future<void>.delayed(const Duration(seconds: 2), _refreshPasswordState);
  }

  void _openFiles() {
    HapticFeedback.selectionClick();
    connect(context, kPersonalHostId, isFileTransfer: true);
    Future<void>.delayed(const Duration(seconds: 2), _refreshPasswordState);
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) => SettingsPage(),
    ));
  }

  void _openFieldGuide(_Palette palette) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) =>
          _FieldGuideSheet(palette: palette),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Palette.of(context);
    final baseOverlay = palette.brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: baseOverlay.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: palette.bg,
        systemNavigationBarIconBrightness: palette.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: palette.bg,
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(painter: _BackdropPainter(palette)),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 38,
                        maxWidth: 600,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _TopBar(
                            palette: palette,
                            onSettings: _openSettings,
                          ),
                          const SizedBox(height: 30),
                          _HeroIntro(palette: palette),
                          const SizedBox(height: 24),
                          _ConnectCard(
                            palette: palette,
                            passwordSaved: _passwordSaved,
                            onConnect: _connectToDesktop,
                          ),
                          const SizedBox(height: 14),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Expanded(
                                  child: _QuickAction(
                                    palette: palette,
                                    icon: CupertinoIcons.folder_fill,
                                    title: 'Files',
                                    subtitle: 'Send or fetch\nfrom Babel',
                                    onTap: _openFiles,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _QuickAction(
                                    palette: palette,
                                    icon: Icons.menu_book_rounded,
                                    title: 'Field guide',
                                    subtitle: 'Touch, keys,\nclipboard',
                                    onTap: () => _openFieldGuide(palette),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SetupCard(
                            palette: palette,
                            passwordSaved: _passwordSaved,
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: Text(
                              'PRIVATE BUILD  ·  POWERED BY RUSTDESK',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: palette.muted.withOpacity(0.78),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Palette {
  final Brightness brightness;
  final Color bg;
  final Color bgBottom;
  final Color surface;
  final Color outline;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;
  final Color success;
  final Color dot;

  const _Palette({
    required this.brightness,
    required this.bg,
    required this.bgBottom,
    required this.surface,
    required this.outline,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.success,
    required this.dot,
  });

  static const dark = _Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF091015),
    bgBottom: Color(0xFF0D171C),
    surface: Color(0xFF121D24),
    outline: Color(0x1FFFFFFF),
    text: Color(0xFFF3EEE4),
    muted: Color(0xFF90A0A8),
    accent: Color(0xFFF3B15B),
    accentInk: Color(0xFF1A1208),
    accentSoft: Color(0x1FF3B15B),
    success: Color(0xFF6EE7C0),
    dot: Color(0x0CFFFFFF),
  );

  static const light = _Palette(
    brightness: Brightness.light,
    bg: Color(0xFFF7F2E9),
    bgBottom: Color(0xFFEFE9DD),
    surface: Color(0xFFFFFDF8),
    outline: Color(0xFFE3DACB),
    text: Color(0xFF162127),
    muted: Color(0xFF66747B),
    accent: Color(0xFFA95D1F),
    accentInk: Color(0xFFFFF8ED),
    accentSoft: Color(0x1AA95D1F),
    success: Color(0xFF0F8B6D),
    dot: Color(0x11162127),
  );

  static _Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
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

class _BackdropPainter extends CustomPainter {
  final _Palette p;

  const _BackdropPainter(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[p.bg, p.bgBottom],
        ).createShader(rect),
    );

    final warmRect = Rect.fromCircle(
      center: Offset(size.width * 1.02, size.height * 0.02),
      radius: size.width * 0.86,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            p.accent.withOpacity(p.brightness == Brightness.dark ? 0.14 : 0.11),
            p.accent.withOpacity(0),
          ],
        ).createShader(warmRect),
    );

    final coolRect = Rect.fromCircle(
      center: Offset(-size.width * 0.1, size.height * 0.74),
      radius: size.width * 0.95,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFF2B9B9B)
                .withOpacity(p.brightness == Brightness.dark ? 0.13 : 0.07),
            const Color(0xFF2B9B9B).withOpacity(0),
          ],
        ).createShader(coolRect),
    );

    final dotPaint = Paint()..color = p.dot;
    const gap = 26.0;
    for (double y = 12; y < size.height; y += gap) {
      final offset = ((y - 12) / gap).round().isEven ? 0.0 : gap / 2;
      for (double x = 10 + offset; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.05, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.p != p;
}

class _TopBar extends StatelessWidget {
  final _Palette palette;
  final VoidCallback onSettings;

  const _TopBar({required this.palette, required this.onSettings});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: palette.accentSoft,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: palette.accent.withOpacity(0.24)),
          ),
          child: CustomPaint(
            painter: _ArchMarkPainter(
              color: palette.accent,
              dotColor: palette.accent,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            'BABEL REMOTE',
            style: TextStyle(
              color: palette.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.1,
            ),
          ),
        ),
        Tooltip(
          message: 'Settings',
          child: Material(
            color: palette.surface,
            shape: CircleBorder(
              side: BorderSide(color: palette.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onSettings,
              child: SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  CupertinoIcons.gear_alt,
                  color: palette.text,
                  size: 21,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroIntro extends StatelessWidget {
  final _Palette palette;

  const _HeroIntro({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 18,
              height: 1.5,
              color: palette.accent,
            ),
            const SizedBox(width: 9),
            Text(
              'YOUR DESKTOP, WITHIN REACH',
              style: TextStyle(
                color: palette.accent,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.45,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(text: 'Back at '),
              TextSpan(
                text: 'Babel.',
                style: TextStyle(color: palette.accent),
              ),
            ],
          ),
          style: TextStyle(
            color: palette.text,
            fontSize: 47,
            fontWeight: FontWeight.w800,
            height: 1.05,
            letterSpacing: -1.7,
          ),
        ),
        const SizedBox(height: 13),
        Text(
          'Your Windows desk over Tailscale. No public ID. No one else.',
          style: TextStyle(
            color: palette.muted,
            fontSize: 15.5,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _ConnectCard extends StatelessWidget {
  final _Palette palette;
  final bool passwordSaved;
  final VoidCallback onConnect;

  const _ConnectCard({
    required this.palette,
    required this.passwordSaved,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    const ivory = Color(0xFFF6F0E5);
    const warmAccent = Color(0xFFF6B45C);
    const mint = Color(0xFF6EE7C0);
    const ink = Color(0xFF081217);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF15303A), Color(0xFF0B171E)],
        ),
        border: Border.all(color: const Color(0x40F6B45C), width: 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(
                palette.brightness == Brightness.dark ? 0.34 : 0.16),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(painter: _SignalPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: mint.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: mint.withOpacity(0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: mint,
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: mint.withOpacity(0.55),
                                  blurRadius: 7,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 7),
                          const Text(
                            'TAILSCALE DIRECT',
                            style: TextStyle(
                              color: mint,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      CupertinoIcons.lock_shield_fill,
                      color: warmAccent,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Windows desktop',
                            style: TextStyle(
                              color: Color(0xFFA7B7BD),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            kPersonalHostName,
                            style: TextStyle(
                              color: ivory,
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.9,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.only(top: 2.5),
                                child: Icon(
                                  CupertinoIcons.link,
                                  color: Color(0xFF8FA4AD),
                                  size: 13,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  kPersonalHostId,
                                  style: const TextStyle(
                                    color: Color(0xFF9CB0B8),
                                    fontFamily: 'Menlo',
                                    fontFamilyFallback: <String>[
                                      'monospace',
                                      'Courier',
                                    ],
                                    fontSize: 12.5,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const _DesktopGlyph(),
                  ],
                ),
                const SizedBox(height: 25),
                Semantics(
                  button: true,
                  label: passwordSaved
                      ? 'Connect to Babel'
                      : 'Set up and connect to Babel',
                  child: Material(
                    color: warmAccent,
                    borderRadius: BorderRadius.circular(19),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onConnect,
                      splashColor: ink.withOpacity(0.12),
                      highlightColor: ink.withOpacity(0.07),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 62),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 13, 13, 13),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  passwordSaved
                                      ? 'Connect to Babel'
                                      : 'Set up & connect',
                                  style: const TextStyle(
                                    color: ink,
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: ink,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  CupertinoIcons.arrow_up_right,
                                  color: warmAccent,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 1.5),
                      child: Icon(
                        passwordSaved
                            ? CupertinoIcons.check_mark_circled_solid
                            : CupertinoIcons.lock,
                        color: passwordSaved ? mint : const Color(0xFF9CB0B8),
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        passwordSaved
                            ? 'Password saved on this iPhone. One tap from now on.'
                            : 'Your password is asked once, then remembered on this iPhone.',
                        style: const TextStyle(
                          color: Color(0xFFB4C2C7),
                          fontSize: 12.5,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalPainter extends CustomPainter {
  const _SignalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.94, 14);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        origin,
        42.0 + i * 27,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = const Color(0xFFF6B45C).withOpacity(0.15 - i * 0.03),
      );
    }
    final glowRect = Rect.fromCircle(center: origin, radius: 86);
    canvas.drawCircle(
      origin,
      86,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFF6B45C).withOpacity(0.13),
            const Color(0xFFF6B45C).withOpacity(0),
          ],
        ).createShader(glowRect),
    );
  }

  @override
  bool shouldRepaint(covariant _SignalPainter oldDelegate) => false;
}

class _DesktopGlyph extends StatelessWidget {
  const _DesktopGlyph();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 86,
      child: Stack(
        alignment: Alignment.topCenter,
        children: <Widget>[
          Container(
            width: 94,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF244A54), Color(0xFF10252E)],
              ),
              border: Border.all(color: const Color(0x4DF6F0E5), width: 1.2),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              children: <Widget>[
                const Positioned(
                  left: 10,
                  top: 10,
                  child: Row(
                    children: <Widget>[
                      _WindowDot(color: Color(0xFFF6B45C)),
                      SizedBox(width: 4),
                      _WindowDot(color: Color(0xFF6EE7C0)),
                      SizedBox(width: 4),
                      _WindowDot(color: Color(0xFF6B8793)),
                    ],
                  ),
                ),
                Positioned(
                  left: 11,
                  right: 11,
                  top: 25,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F0E5).withOpacity(0.24),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: 11,
                  top: 34,
                  child: Container(
                    width: 37,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6B45C).withOpacity(0.72),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: 11,
                  top: 43,
                  child: Container(
                    width: 24,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F0E5).withOpacity(0.22),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 8,
                  child: CustomPaint(
                    size: const Size(20, 20),
                    painter: _ArchMarkPainter(
                      color: const Color(0xFFF6B45C),
                      dotColor: const Color(0xFF6EE7C0),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 4,
            child: Column(
              children: <Widget>[
                Container(
                  width: 24,
                  height: 15,
                  decoration: BoxDecoration(
                    color: const Color(0xFF122831),
                    border: Border.all(
                      color: const Color(0x3DF6F0E5),
                      width: 1,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(4),
                    ),
                  ),
                ),
                Container(
                  width: 56,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF23424C),
                    borderRadius: BorderRadius.circular(4),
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

class _WindowDot extends StatelessWidget {
  final Color color;

  const _WindowDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final _Palette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: palette.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 92),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: palette.accent, size: 20),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SetupCard extends StatelessWidget {
  final _Palette palette;
  final bool passwordSaved;

  const _SetupCard({required this.palette, required this.passwordSaved});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'ONE-TAP CHECKLIST',
            style: TextStyle(
              color: palette.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 5),
          _SetupRow(
            palette: palette,
            icon: CupertinoIcons.lock_shield_fill,
            title: 'Private route',
            subtitle: 'Tailscale direct to $kPersonalHostName',
            done: true,
          ),
          _SetupRow(
            palette: palette,
            icon: passwordSaved
                ? CupertinoIcons.check_mark_circled_solid
                : CupertinoIcons.lock_open_fill,
            title: 'Password',
            subtitle: passwordSaved
                ? 'Remembered on this iPhone'
                : 'Asked once on your first connection',
            done: passwordSaved,
          ),
          _SetupRow(
            palette: palette,
            icon: Icons.tune_rounded,
            title: 'Thumb-first control',
            subtitle: 'Touch mode, adaptive view, 60 fps target, larger keys',
            done: true,
            last: true,
          ),
        ],
      ),
    );
  }
}

class _SetupRow extends StatelessWidget {
  final _Palette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final bool last;

  const _SetupRow({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    final markColor = done ? palette.success : palette.accent;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 9 : 0),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: markColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: markColor, size: 15),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 12.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!last)
            Divider(
              height: 1,
              thickness: 1,
              color: palette.outline.withOpacity(0.7),
            ),
        ],
      ),
    );
  }
}

class _FieldGuideSheet extends StatelessWidget {
  final _Palette palette;

  const _FieldGuideSheet({required this.palette});

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.86;
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: palette.outline),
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
                    color: palette.muted.withOpacity(0.38),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Babel, in your hand',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: palette.muted),
                  ),
                ],
              ),
              Text(
                'The useful bits, without digging through a menu.',
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              _GuideSectionTitle(palette: palette, text: 'TOUCH & POINTER'),
              _GuideRow(
                palette: palette,
                icon: Icons.touch_app_rounded,
                title: 'One-finger tap · left click',
                body:
                    'A long press is right-click. Drag with one finger to drag. Pinch or use two fingers to move around the canvas.',
              ),
              _GuideRow(
                palette: palette,
                icon: Icons.control_point_rounded,
                title: 'Floating pointer stays on',
                body:
                    'Touch mode is the new default. Use the floating arrows for fine movement and its buttons for scroll, left, right and drag.',
              ),
              _GuideRow(
                palette: palette,
                icon: Icons.tune_rounded,
                title: 'Not feeling it? Switch modes',
                body:
                    'Tap the mouse / touch icon in the session bar to switch between Touch mode and Mouse mode, and to resize the floating pointer.',
              ),
              const SizedBox(height: 10),
              _GuideSectionTitle(palette: palette, text: 'KEYS & CLIPBOARD'),
              _GuideRow(
                palette: palette,
                icon: Icons.keyboard_alt_rounded,
                title: 'Type with the iPhone keyboard',
                body:
                    'The keyboard button opens the keys page. A larger modifier rail appears above it with Ctrl, Alt, Shift, Win, Enter, arrows and everyday shortcuts. Pin it to keep it around.',
              ),
              _GuideRow(
                palette: palette,
                icon: Icons.content_paste_rounded,
                title: 'Paste what is on your iPhone',
                body:
                    'The new clipboard button in the session bar sends your copied text to the remote cursor as keystrokes. No need to open the ⋯ menu.',
              ),
              _GuideRow(
                palette: palette,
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
  final _Palette palette;
  final String text;

  const _GuideSectionTitle({required this.palette, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Text(
        text,
        style: TextStyle(
          color: palette.accent,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final _Palette palette;
  final IconData icon;
  final String title;
  final String body;

  const _GuideRow({
    required this.palette,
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
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: palette.accent, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 13,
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
