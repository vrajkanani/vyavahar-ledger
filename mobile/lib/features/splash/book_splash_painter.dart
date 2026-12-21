import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Layered custom painter driving the cold-start book-opening animation from
/// `0.0` to `1.0` with cached `Path`s, `Paint`s, and `TextPainter`s.
///
/// Layers are separated cleanly (`_paintBackgroundLayer`,
/// `_paintBackAndPagesLayer`, `_paintFrontCoverLayer`, `_paintMandalaLayer`,
/// `_paintCoinLayer`, `_paintRibbonLayer`) so any layer can later be swapped.
class BookSplashPainter extends CustomPainter {
  BookSplashPainter({
    required this.animation,
    required this.targetSurfaceColor,
    required this.isDarkTarget,
    required this.reducedMotion,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color targetSurfaceColor;
  final bool isDarkTarget;
  final bool reducedMotion;

  // Storyboard normalized breakpoints (out of 1400 ms).
  static const double _tCoverStart = 150 / 1400; // 0.1071
  static const double _tCoverEnd = 750 / 1400; // 0.5357
  static const double _tCoinStart = 450 / 1400; // 0.3214
  static const double _tCoinEnd = 950 / 1400; // 0.6786
  static const double _tExpandStart = 800 / 1400; // 0.5714
  static const double _tExpandEnd = 1200 / 1400; // 0.8571
  static const double _tDarkBlendStart = 1050 / 1400; // 0.75

  // Cached paints (allocated once per painter instance).
  static final Paint _navyPaint = Paint()..color = AppTokens.splashNavy;
  static final Paint _spinePaint = Paint()..color = AppTokens.splashSpineBlue;
  static final Paint _coverPaint = Paint()..color = AppTokens.splashCoverBlue;
  static final Paint _coverBackPaint = Paint()..color = const Color(0xFF2B4760);
  static final Paint _pagesPaint = Paint()..color = AppTokens.splashPagesWhite;
  static final Paint _ribbonPaint = Paint()..color = AppTokens.splashRibbonBlue;
  static final Paint _mandalaStrokePaint = Paint()
    ..color = AppTokens.splashMandalaGold
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final Paint _mandalaDotPaint = Paint()
    ..color = AppTokens.splashMandalaGold
    ..style = PaintingStyle.fill;
  static final Paint _coinRimPaint = Paint()..color = AppTokens.splashCoinRim;
  static final Paint _coinInnerRingPaint = Paint()
    ..color = AppTokens.splashCoinGlyph.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke;

  // Cached procedural geometry keyed by radius/size.
  double? _cachedMandalaRadius;
  Path? _cachedMandalaPath;
  List<Offset>? _cachedMandalaDots;

  double? _cachedCoinRadius;
  TextPainter? _cachedRupeePainter;
  Paint? _cachedCoinFacePaint;

  double _segment(double t, double start, double end, Curve curve) {
    if (t <= start) return 0.0;
    if (t >= end) return 1.0;
    return curve.transform((t - start) / (end - start));
  }

  void _ensureMandalaCache(double radius) {
    if (_cachedMandalaRadius == radius && _cachedMandalaPath != null) return;
    _cachedMandalaRadius = radius;

    final path = Path();
    final dots = <Offset>[];
    const petalCount = 12;

    // Concentric rings
    path.addOval(Rect.fromCircle(center: Offset.zero, radius: radius * 0.24));
    path.addOval(Rect.fromCircle(center: Offset.zero, radius: radius * 0.42));
    path.addOval(Rect.fromCircle(center: Offset.zero, radius: radius * 0.68));

    // Inner & outer symmetric petal rings + tip dots
    for (var i = 0; i < petalCount; i++) {
      final angle = (2 * math.pi * i) / petalCount;
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final perpX = -sinA;
      final perpY = cosA;

      // Inner petal
      final innerBase = Offset(cosA * radius * 0.42, sinA * radius * 0.42);
      final innerTip = Offset(cosA * radius * 0.66, sinA * radius * 0.66);
      final innerLeft = Offset(
        cosA * radius * 0.54 + perpX * radius * 0.09,
        sinA * radius * 0.54 + perpY * radius * 0.09,
      );
      final innerRight = Offset(
        cosA * radius * 0.54 - perpX * radius * 0.09,
        sinA * radius * 0.54 - perpY * radius * 0.09,
      );
      path.moveTo(innerBase.dx, innerBase.dy);
      path.quadraticBezierTo(
          innerLeft.dx, innerLeft.dy, innerTip.dx, innerTip.dy);
      path.quadraticBezierTo(
          innerRight.dx, innerRight.dy, innerBase.dx, innerBase.dy);

      // Outer scalloped lotus petal
      final outerBase = Offset(cosA * radius * 0.68, sinA * radius * 0.68);
      final outerTip = Offset(cosA * radius * 0.96, sinA * radius * 0.96);
      final outerLeft = Offset(
        cosA * radius * 0.84 + perpX * radius * 0.14,
        sinA * radius * 0.84 + perpY * radius * 0.14,
      );
      final outerRight = Offset(
        cosA * radius * 0.84 - perpX * radius * 0.14,
        sinA * radius * 0.84 - perpY * radius * 0.14,
      );
      path.moveTo(outerBase.dx, outerBase.dy);
      path.quadraticBezierTo(
          outerLeft.dx, outerLeft.dy, outerTip.dx, outerTip.dy);
      path.quadraticBezierTo(
          outerRight.dx, outerRight.dy, outerBase.dx, outerBase.dy);

      // Small gold dot between outer petal tips
      final halfAngle = angle + (math.pi / petalCount);
      dots.add(Offset(
        math.cos(halfAngle) * radius * 0.94,
        math.sin(halfAngle) * radius * 0.94,
      ));
    }

    _cachedMandalaPath = path;
    _cachedMandalaDots = dots;
  }

  void _ensureCoinCache(double coinRadius) {
    if (_cachedCoinRadius == coinRadius && _cachedRupeePainter != null) return;
    _cachedCoinRadius = coinRadius;

    _cachedCoinFacePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppTokens.splashCoinHighlight,
          AppTokens.splashCoinGold,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: coinRadius));

    final tp = TextPainter(
      text: TextSpan(
        text: '₹',
        style: TextStyle(
          fontFamily: AppTokens.fontFamily,
          fontFamilyFallback: AppTokens.fontFamilyFallback,
          fontSize: coinRadius * 1.15,
          fontWeight: FontWeight.w700,
          color: AppTokens.splashCoinGlyph,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _cachedRupeePainter = tp;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = reducedMotion ? 0.0 : animation.value.clamp(0.0, 1.0);
    final coverT = _segment(t, _tCoverStart, _tCoverEnd, Curves.easeInOutCubic);
    final coinMoveT = _segment(t, _tCoinStart, _tCoinEnd, Curves.easeOutBack);
    final coinSpinT = _segment(t, _tCoinStart, _tCoinEnd, Curves.easeInOut);
    final expandT =
        _segment(t, _tExpandStart, _tExpandEnd, Curves.easeInOutCubic);
    final darkBlendT = isDarkTarget
        ? _segment(t, _tDarkBlendStart, 1.0, Curves.easeInOut)
        : 0.0;

    // Book base proportions matching app_icon_512_512.jpeg (~218x268 ratio).
    final shortest = size.shortestSide;
    final bookWidth = (shortest * 0.42).clamp(132.0, 210.0);
    final bookHeight = bookWidth * 1.23;
    final bookCenter = Offset(size.width / 2, size.height / 2);
    final bookRect = Rect.fromCenter(
      center: bookCenter,
      width: bookWidth,
      height: bookHeight,
    );
    final spineWidth = bookWidth * 0.12;
    final cornerRadius = bookWidth * 0.08;

    // Layer 1: Background (Navy -> expanded screen color)
    _paintBackgroundLayer(canvas, size, expandT, darkBlendT);

    // Layer 2 & 3: Back cover, ribbon, and expanding white pages
    _paintBackAndPagesLayer(
      canvas: canvas,
      size: size,
      bookRect: bookRect,
      spineWidth: spineWidth,
      cornerRadius: cornerRadius,
      coverT: coverT,
      expandT: expandT,
      darkBlendT: darkBlendT,
    );

    // Layer 4 & 5: Swinging front cover + cached procedural mandala
    if (expandT < 0.92) {
      _paintFrontCoverLayer(
        canvas: canvas,
        bookRect: bookRect,
        spineWidth: spineWidth,
        cornerRadius: cornerRadius,
        coverT: coverT,
        fadeScale: 1.0 - expandT,
      );
    }

    // Layer 6: Rupee coin (moves with cover up to 450 ms, then pops up & spins)
    _paintCoinLayer(
      canvas: canvas,
      size: size,
      bookRect: bookRect,
      coverT: coverT,
      coinMoveT: coinMoveT,
      coinSpinT: coinSpinT,
      expandT: expandT,
    );
  }

  void _paintBackgroundLayer(
    Canvas canvas,
    Size size,
    double expandT,
    double darkBlendT,
  ) {
    final fullRect = Offset.zero & size;
    if (expandT <= 0.0) {
      canvas.drawRect(fullRect, _navyPaint);
      return;
    }

    final expandedColor = darkBlendT > 0.0
        ? Color.lerp(AppTokens.splashPagesWhite, targetSurfaceColor, darkBlendT)!
        : AppTokens.splashPagesWhite;
    final bgColor = Color.lerp(AppTokens.splashNavy, expandedColor, expandT)!;
    canvas.drawRect(fullRect, Paint()..color = bgColor);
  }

  void _paintBackAndPagesLayer({
    required Canvas canvas,
    required Size size,
    required Rect bookRect,
    required double spineWidth,
    required double cornerRadius,
    required double coverT,
    required double expandT,
    required double darkBlendT,
  }) {
    final fullScaleX = (size.width / bookRect.width) * 1.12;
    final fullScaleY = (size.height / bookRect.height) * 1.12;
    final scale = 1.0 + (math.max(fullScaleX, fullScaleY) - 1.0) * expandT;

    canvas.save();
    canvas.translate(bookRect.center.dx, bookRect.center.dy);
    canvas.scale(scale, scale);
    canvas.translate(-bookRect.center.dx, -bookRect.center.dy);

    final effectiveRadius = cornerRadius * (1.0 - expandT);

    // Back cover & spine visible before pages fill screen
    if (expandT < 0.85) {
      final backRRect = RRect.fromRectAndRadius(
        bookRect,
        Radius.circular(effectiveRadius),
      );
      canvas.drawRRect(backRRect, _spinePaint);

      // Bookmark ribbon tucked at bottom-left like app_icon_512_512.jpeg
      _paintRibbonLayer(canvas, bookRect, spineWidth);
    }

    // White pages block: at bottom edge when closed, filling the inside as the
    // cover swings open, and smoothly matching target dark theme at end.
    final pagesTopInset = bookRect.height * 0.035;
    final pagesRightInset = bookRect.width * 0.035;
    final openPagesRect = Rect.fromLTRB(
      bookRect.left + spineWidth * 0.55,
      bookRect.top + pagesTopInset,
      bookRect.right - pagesRightInset,
      bookRect.bottom - pagesTopInset,
    );

    final closedBottomStrip = Rect.fromLTRB(
      bookRect.left + spineWidth * 0.8,
      bookRect.bottom - bookRect.height * 0.11,
      bookRect.right - pagesRightInset,
      bookRect.bottom - bookRect.height * 0.03,
    );

    final pagesRect = coverT <= 0.0
        ? closedBottomStrip
        : Rect.lerp(
            closedBottomStrip,
            openPagesRect,
            (coverT * 1.35).clamp(0.0, 1.0),
          )!;

    final pageColor = darkBlendT > 0.0
        ? Color.lerp(AppTokens.splashPagesWhite, targetSurfaceColor, darkBlendT)!
        : AppTokens.splashPagesWhite;
    _pagesPaint.color = pageColor;

    final pagesRRect = RRect.fromRectAndRadius(
      pagesRect,
      Radius.circular((effectiveRadius * 0.55).clamp(0.0, 16.0)),
    );
    canvas.drawRRect(pagesRRect, _pagesPaint);

    // Moving soft crease/shadow across pages while cover opens
    if (coverT > 0.05 && coverT < 0.98 && expandT < 0.4) {
      final shadeAlpha = (1.0 - coverT) * 0.16 * (1.0 - expandT * 2.5).clamp(0, 1);
      final shadeWidth = pagesRect.width * (0.65 - coverT * 0.35).clamp(0.15, 0.65);
      final shadeRect = Rect.fromLTWH(
        pagesRect.left,
        pagesRect.top,
        shadeWidth,
        pagesRect.height,
      );
      final shadePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            AppTokens.splashNavy.withValues(alpha: shadeAlpha),
            Colors.transparent,
          ],
        ).createShader(shadeRect);
      canvas.drawRect(shadeRect, shadePaint);
    }

    canvas.restore();
  }

  void _paintRibbonLayer(
    Canvas canvas,
    Rect bookRect,
    double spineWidth,
  ) {
    final rx = bookRect.left + spineWidth * 1.15;
    final rw = bookRect.width * 0.085;
    final ryTop = bookRect.bottom - bookRect.height * 0.06;
    final ryBottom = bookRect.bottom + bookRect.height * 0.045;
    final notchY = ryBottom - rw * 0.32;

    final ribbonPath = Path()
      ..moveTo(rx, ryTop)
      ..lineTo(rx + rw, ryTop)
      ..lineTo(rx + rw, ryBottom)
      ..lineTo(rx + rw / 2, notchY)
      ..lineTo(rx, ryBottom)
      ..close();
    canvas.drawPath(ribbonPath, _ribbonPaint);
  }

  void _paintFrontCoverLayer({
    required Canvas canvas,
    required Rect bookRect,
    required double spineWidth,
    required double cornerRadius,
    required double coverT,
    required double fadeScale,
  }) {
    final angleRad = -160.0 * (math.pi / 180.0) * coverT;
    final pivotX = bookRect.left + spineWidth * 0.35;
    final pivotY = bookRect.center.dy;

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateY(angleRad);

    canvas.save();
    canvas.translate(pivotX, pivotY);
    canvas.transform(transform.storage);
    canvas.translate(-pivotX, -pivotY);

    // Front cover stops slightly above the bottom white page strip when closed.
    final coverRect = Rect.fromLTRB(
      bookRect.left,
      bookRect.top,
      bookRect.right,
      bookRect.bottom - bookRect.height * 0.11,
    );
    final isBackSide = angleRad < -math.pi / 2;

    final coverRRect = RRect.fromRectAndRadius(
      coverRect,
      Radius.circular(cornerRadius),
    );

    if (isBackSide) {
      _coverBackPaint.color =
          const Color(0xFF2B4760).withValues(alpha: fadeScale.clamp(0.0, 1.0));
      canvas.drawRRect(coverRRect, _coverBackPaint);
    } else {
      _coverPaint.color =
          AppTokens.splashCoverBlue.withValues(alpha: fadeScale.clamp(0.0, 1.0));
      canvas.drawRRect(coverRRect, _coverPaint);

      // Left spine shading strip
      final spineRect = Rect.fromLTWH(
        coverRect.left,
        coverRect.top,
        spineWidth,
        coverRect.height,
      );
      canvas.save();
      canvas.clipRRect(coverRRect);
      canvas.drawRect(
        spineRect,
        Paint()
          ..color = AppTokens.splashSpineBlue
              .withValues(alpha: fadeScale.clamp(0.0, 1.0)),
      );
      canvas.restore();

      // Procedural Mandala centered slightly right of spine
      _paintMandalaLayer(
        canvas: canvas,
        center: Offset(
          coverRect.left + coverRect.width * 0.53,
          coverRect.center.dy,
        ),
        radius: coverRect.width * 0.255,
        alpha: fadeScale.clamp(0.0, 1.0),
      );
    }

    canvas.restore();
  }

  void _paintMandalaLayer({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double alpha,
  }) {
    _ensureMandalaCache(radius);
    _mandalaStrokePaint
      ..strokeWidth = (radius * 0.042).clamp(1.2, 2.5)
      ..color = AppTokens.splashMandalaGold.withValues(alpha: alpha);
    _mandalaDotPaint.color = AppTokens.splashMandalaGold.withValues(alpha: alpha);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawPath(_cachedMandalaPath!, _mandalaStrokePaint);
    for (final dot in _cachedMandalaDots!) {
      canvas.drawCircle(dot, radius * 0.025, _mandalaDotPaint);
    }
    canvas.restore();
  }

  void _paintCoinLayer({
    required Canvas canvas,
    required Size size,
    required Rect bookRect,
    required double coverT,
    required double coinMoveT,
    required double coinSpinT,
    required double expandT,
  }) {
    final coverCoinRadius = bookRect.width * 0.165;
    final settledCoinRadius = coverCoinRadius * 1.18;

    // On closed cover, coin rests slightly right of mandala center (matching JPEG).
    final closedCoinCenter = Offset(
      bookRect.left + bookRect.width * 0.65,
      bookRect.top + bookRect.height * 0.445,
    );

    // Track swinging cover projection until 450 ms (_tCoinStart) so handoff is seamless.
    final spinePivotX = bookRect.left + bookRect.width * 0.12 * 0.35;
    final coverAngleAtStart =
        -160.0 * (math.pi / 180.0) * _segment(_tCoinStart, _tCoverStart, _tCoverEnd, Curves.easeInOutCubic);
    final currentAngle = -160.0 * (math.pi / 180.0) * coverT;

    final startDx = closedCoinCenter.dx - spinePivotX;
    final launchStartPos = Offset(
      spinePivotX + startDx * math.cos(coverAngleAtStart),
      closedCoinCenter.dy,
    );

    // Settled coin target sits cleanly in upper-middle above expanded pages & title.
    final settledPos = Offset(
      size.width / 2,
      size.height * 0.34,
    );

    final Offset coinPos;
    final double coinRadius;
    final double spinScaleX;
    final bool showFrontFace;

    if (coinMoveT <= 0.0) {
      // Riding on the front cover
      final dx = closedCoinCenter.dx - spinePivotX;
      final cosA = math.cos(currentAngle);
      coinPos = Offset(spinePivotX + dx * cosA, closedCoinCenter.dy);
      coinRadius = coverCoinRadius;
      spinScaleX = cosA.abs().clamp(0.08, 1.0);
      showFrontFace = cosA >= 0;
    } else {
      final easedPos = Offset.lerp(launchStartPos, settledPos, coinMoveT)!;
      // Slight upward arc while flying out
      final arcLift = -math.sin(coinSpinT * math.pi) * (bookRect.height * 0.10);
      coinPos = Offset(easedPos.dx, easedPos.dy + arcLift);
      coinRadius = coverCoinRadius +
          (settledCoinRadius - coverCoinRadius) * coinMoveT.clamp(0.0, 1.2);
      final spinAngle = 2 * math.pi * coinSpinT;
      final cosS = math.cos(spinAngle);
      spinScaleX = cosS.abs().clamp(0.12, 1.0);
      showFrontFace = cosS >= 0 || coinSpinT >= 0.92;
    }

    _ensureCoinCache(coinRadius);

    canvas.save();
    canvas.translate(coinPos.dx, coinPos.dy);
    canvas.scale(spinScaleX, 1.0);

    // Outer gold coin rim
    canvas.drawCircle(Offset.zero, coinRadius, _coinRimPaint);
    // Inner face gradient
    canvas.drawCircle(Offset.zero, coinRadius * 0.87, _cachedCoinFacePaint!);
    // Subtle inner bevel ring
    _coinInnerRingPaint.strokeWidth = (coinRadius * 0.05).clamp(1.2, 2.5);
    canvas.drawCircle(Offset.zero, coinRadius * 0.76, _coinInnerRingPaint);

    if (showFrontFace && spinScaleX > 0.22) {
      final tp = _cachedRupeePainter!;
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BookSplashPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.targetSurfaceColor != targetSurfaceColor ||
        oldDelegate.isDarkTarget != isDarkTarget ||
        oldDelegate.reducedMotion != reducedMotion;
  }
}
