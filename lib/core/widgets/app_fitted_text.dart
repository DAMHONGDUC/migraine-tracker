import 'dart:math' as math;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// One line that shrinks to fit. With [peers], every one of them comes out at the size the widest needs.
class AppFittedText extends StatelessWidget {
  const AppFittedText(
    this.label, {
    required this.style,
    this.textAlign = TextAlign.center,
    this.peers = const <String>[],
    super.key,
  });

  final String label;
  final TextStyle style;
  final TextAlign textAlign;

  /// Texts that take this one's place in turn; the size must not jump between them.
  final List<String> peers;

  static const double _step = 0.5;

  double get _largest =>
      (style.fontSize ?? SDSpacingConstant.sp15).roundToDouble();

  double get _smallest => SDSpacingConstant.sp8.roundToDouble();

  double _widest(BuildContext context, double size) {
    double widest = 0;

    for (final String text in <String>[label, ...peers]) {
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(fontSize: size),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();

      widest = math.max(widest, painter.width);
      painter.dispose();
    }

    return widest;
  }

  double _shared(BuildContext context, double maxWidth) {
    final double widest = _widest(context, _largest);

    if (widest <= maxWidth || !maxWidth.isFinite) return _largest;

    // Letter spacing does not scale with the size, so the estimate walks down until it fits.
    double size =
        (_largest * maxWidth / widest / _step).floorToDouble() * _step;
    while (size > _smallest && _widest(context, size) > maxWidth) {
      size -= _step;
    }

    return math.max(size, _smallest);
  }

  @override
  Widget build(BuildContext context) {
    if (peers.isEmpty) {
      return AutoSizeText(
        label,
        style: style.copyWith(fontSize: _largest),
        textAlign: textAlign,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        minFontSize: _smallest,
        stepGranularity: 0.1,
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Text(
          label,
          style: style.copyWith(
            fontSize: _shared(context, constraints.maxWidth),
          ),
          textAlign: textAlign,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}
