import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/theme/app_padding.dart';
import '../../../../core/widgets/app_skeleton.dart';

/// The shape of an analysis that has not been computed yet.
///
/// **Only where the wait is real.** The correlation engines run over the local
/// database and settle in a frame or two, so a placeholder there would flash —
/// which hard rule 3 forbids outright. The bodies that use this one are
/// waiting on a HealthKit read, which takes as long as it takes.
///
/// A sentence, then the two figures under it: the same three shapes every one
/// of these bodies resolves into, so nothing moves when the numbers land.
class InsightBodySkeleton extends StatelessWidget {
  const InsightBodySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AppSkeletonLine(),
        SizedBox(height: AppSkeletonLine.gap),
        const AppSkeletonLine(fraction: 0.6),
        SizedBox(height: SDSpacingConstant.h16),
        SDSkeleton(height: SDSpacingConstant.h44),
        SizedBox(height: AppPadding.listItemGap),
        SDSkeleton(height: SDSpacingConstant.h44),
      ],
    );
  }
}
