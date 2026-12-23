part of 'onboarding_screen.dart';

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({
    required this.icon,
    required this.title,
    required this.body,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SDIcon(icon, size: SDIconSize.hero, color: context.palette.primary),
          SizedBox(height: SDSpacingConstant.h24),
          Text(title, style: AppTextStyle.titleLarge.w600),
          SizedBox(height: SDSpacingConstant.h12),
          Text(body, style: AppTextStyle.bodyLarge.secondary),
          if (footer != null) ...[
            SizedBox(height: SDSpacingConstant.h24),
            footer!,
          ],
        ],
      ),
    );
  }
}
