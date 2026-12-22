part of 'current_weather_card.dart';

/// The weather card with no position to draw: what the reading needs, and the button that grants it.
class _LocationPrompt extends ConsumerWidget {
  const _LocationPrompt();

  Future<void> _request(BuildContext context, WidgetRef ref) async {
    SDLogger.action(LogTagConstant.location, 'Enable location', 'weather card');

    try {
      final bool granted = await ref
          .read(appPermissionProvider)
          .ensure(context, AppPermissionType.location);

      SDLogger.info(LogTagConstant.location, 'Location answered', granted);
      // Whichever way it went: a denial that has become permanent changes what the next tap does, and only re-reading the status can tell.
      ref.invalidate(locationPermissionProvider);

      // And the reading itself, or the grant buys nothing.
      if (granted) {
        ref.invalidate(weatherReportProvider);
        ref.invalidate(placeNameProvider);
      }
    } catch (error, stackTrace) {
      SDLogger.error(
        LogTagConstant.location,
        'Requesting location from the weather card failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SDCard(
      color: WeatherCard.wash(context),
      padding: EdgeInsets.symmetric(
        horizontal: SDSpacingConstant.w16,
        vertical: SDSpacingConstant.h12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SDIcon(
                AppIconConstant.locationOff,
                size: SDIconSize.large,
                color: context.palette.muted,
              ),
              SizedBox(width: SDSpacingConstant.w8),
              Expanded(
                child: Text(
                  context.l10n.weatherLocationOffBody,
                  style: AppTextStyle.bodyMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SDButton(
              label: context.l10n.weatherLocationOffAction,
              size: SDButtonSize.small,
              onPressed: () => _request(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}
