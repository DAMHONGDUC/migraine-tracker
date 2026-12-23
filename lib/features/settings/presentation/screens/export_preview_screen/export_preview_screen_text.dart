part of 'export_preview_screen.dart';

/// A JSON export, read as its own text.
class _TextBody extends ConsumerWidget {
  const _TextBody({required this.exportId, required this.filename});

  final String exportId;
  final String filename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<ExportPreview> preview = ref.watch(
      exportPreviewProvider(exportId),
    );

    return switch (preview) {
      AsyncData<ExportPreview>(value: final ExportPreview value) => ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          _FileName(filename: filename),
          SizedBox(height: AppPadding.listItemGap),
          SDCard(
            child: Padding(
              padding: EdgeInsets.all(SDSpacingConstant.w16),
              // Its own horizontal scroll, so long lines run off the card rather than off the page.
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  value.text,
                  style: AppTextStyle.bodySmall,
                ),
              ),
            ),
          ),
          if (value.isTruncated) ...<Widget>[
            SizedBox(height: AppPadding.listItemGap),
            Text(
              l10n.exportPreviewTruncated,
              style: AppTextStyle.bodySmall.secondary,
            ),
          ],
        ],
      ),
      // The row is still here but its file is not — the same thing the actions sheet says when share or save is picked.
      AsyncError<ExportPreview>() => SDEmptyState(
        icon: AppIconConstant.document,
        title: l10n.exportFileMissing,
        kind: SDEmptyKind.page,
      ),
      // The shape is known — a page of lines — so it is drawn rather than spun for.
      _ => const _TextSkeleton(),
    };
  }
}

/// A page of lines, in place of the page that has not been read off disk yet.
class _TextSkeleton extends StatelessWidget {
  const _TextSkeleton();

  /// Enough to fill the shortest screen this generation ships on.
  static const int lines = 14;

  /// Ragged like real text, and repeated rather than random so the placeholder
  /// does not redraw differently on every rebuild.
  static const List<double> fractions = <double>[1, 0.92, 0.68, 0.85];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.screen(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < lines; i++) ...<Widget>[
            if (i > 0) SizedBox(height: AppSkeletonLine.gap),
            AppSkeletonLine(fraction: fractions[i % fractions.length]),
          ],
        ],
      ),
    );
  }
}
