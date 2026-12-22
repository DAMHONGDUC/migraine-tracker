part of 'settings_screen.dart';

/// Account, notifications, language — the app itself.
class _GeneralSection extends ConsumerWidget {
  const _GeneralSection();

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final AppLanguage current = AppLanguage.fromCode(
      ref.read(localeControllerProvider)?.languageCode,
    );

    // Inline: a LanguageSheet widget would wrap this and add nothing.
    final AppLanguage? picked = await SDOptionSheet<AppLanguage>(
      title: context.l10n.settingsLanguage,
      selected: current,
      options: <SDOption<AppLanguage>>[
        for (final AppLanguage language in AppLanguage.values)
          SDOption<AppLanguage>(language, language.label(context)),
      ],
    ).show(context, closeLabel: context.l10n.commonClose);
    if (picked == null) return;

    await ref.read(localeControllerProvider.notifier).set(picked.locale);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLanguage current = AppLanguage.fromCode(
      ref.watch(localeControllerProvider)?.languageCode,
    );

    return Column(
      children: [
        const AccountSection(),
        // Always, account or not: premium is not account-based content (App Store 5.1.1(v)), so the row that reports and sells it cannot sit behind a sign-in.
        const PremiumSettingsTile(),
        const NotificationsSettingsTile(),
        SettingsTile(
          icon: AppIconConstant.language,
          title: context.l10n.settingsLanguage,
          value: current.label(context),
          onTap: () => _pickLanguage(context, ref),
        ),
      ],
    );
  }
}

/// The domain enum stays pure Dart, so [Locale] and the label attach here.
extension _AppLanguageX on AppLanguage {
  Locale? get locale {
    final String? code = languageCode;

    return code == null ? null : Locale(code);
  }

  String label(BuildContext context) => switch (this) {
    AppLanguage.system => context.l10n.settingsLanguageSystem,
    AppLanguage.english => context.l10n.settingsLanguageEnglish,
    AppLanguage.vietnamese => context.l10n.settingsLanguageVietnamese,
    AppLanguage.japanese => context.l10n.settingsLanguageJapanese,
    AppLanguage.german => context.l10n.settingsLanguageGerman,
    AppLanguage.spanish => context.l10n.settingsLanguageSpanish,
    AppLanguage.french => context.l10n.settingsLanguageFrench,
    AppLanguage.chinese => context.l10n.settingsLanguageChinese,
  };
}
