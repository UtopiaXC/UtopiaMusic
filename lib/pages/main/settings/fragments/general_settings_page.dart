import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restart_app/restart_app.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/pages/main/settings/widgets/settings_widgets.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/security_provider.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/update_util.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/common/liquid_glass_switch.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';

class GeneralSettingsPage extends StatelessWidget {
  final bool embedded;

  const GeneralSettingsPage({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final playerProvider = Provider.of<PlayerProvider>(context);
    final securityProvider = Provider.of<SecurityProvider>(context);
    final bool isDesktopUi = FluentTheme.isFluent(context);
    final bool isZh = Localizations.localeOf(context).languageCode == 'zh';

    return SettingsFragmentScaffold(
      title: S.of(context).pages_settings_tag_general,
      embedded: embedded,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          SettingsGroup(
            title: S.of(context).pages_settings_tag_general_global,
            children: [
              ListTile(
                title: Text(
                  S.of(context).pages_settings_tag_general_global_language,
                ),
                trailing: LiquidGlassDropdown<Locale?>(
                  value: SettingsProvider.matchSupportedLocale(
                    settingsProvider.locale,
                    S.delegate.supportedLocales,
                  ),
                  underline: const SizedBox(),
                  alignment: Alignment.centerRight,
                  onChanged: (Locale? newLocale) {
                    settingsProvider.setLocale(newLocale);
                  },
                  items: [
                    DropdownMenuItem<Locale?>(
                      value: null,
                      child: Text(
                        S
                            .of(context)
                            .pages_settings_tag_general_global_language_system,
                      ),
                    ),
                    ..._orderedSupportedLocales(S.delegate.supportedLocales)
                        .map<DropdownMenuItem<Locale>>((Locale locale) {
                          return DropdownMenuItem<Locale>(
                            value: locale,
                            child: Text(_localeDisplayName(locale)),
                          );
                        }),
                  ],
                ),
              ),
              if (isDesktopUi) ...[
                ListTile(
                  leading: const Icon(Icons.vertical_align_top_outlined, size: 20),
                  title: Text(S.of(context).desktop_close_action),
                  subtitle: Text(S.of(context).desktop_close_action_desc),
                  trailing: FluentSegmentedControl<DesktopCloseAction>(
                    value: settingsProvider.desktopCloseAction,
                    onChanged: settingsProvider.setDesktopCloseAction,
                    items: [
                      FluentSegmentItem(
                        value: DesktopCloseAction.ask,
                        label: S.of(context).desktop_close_action_ask,
                      ),
                      FluentSegmentItem(
                        value: DesktopCloseAction.minimizeToTray,
                        label: S.of(context).desktop_close_action_tray,
                      ),
                      FluentSegmentItem(
                        value: DesktopCloseAction.exit,
                        label: S.of(context).desktop_close_action_exit,
                      ),
                    ],
                  ),
                ),
                LiquidGlassSwitchListTile(
                  secondary: const Icon(Icons.push_pin_outlined, size: 20),
                  title: Text(S.of(context).desktop_always_on_top),
                  subtitle: Text(S.of(context).desktop_always_on_top_desc),
                  value: settingsProvider.desktopAlwaysOnTop,
                  onChanged: settingsProvider.setDesktopAlwaysOnTop,
                ),
              ],
            ],
          ),
          SettingsGroup(
            title: S.of(context).pages_settings_tag_general_update,
            children: [
              LiquidGlassSwitchListTile(
                title: Text(
                  S.of(context).pages_settings_tag_general_update_auto_check,
                ),
                value: settingsProvider.autoCheckUpdate,
                onChanged: (bool value) {
                  settingsProvider.setAutoCheckUpdate(value);
                  if (value) {
                    UpdateUtil.checkAndShow(context, isManualCheck: false);
                  }
                },
              ),
              LiquidGlassSwitchListTile(
                title: Text(
                  S.of(context).pages_settings_tag_general_update_check_beta,
                ),
                value: settingsProvider.checkPreRelease,
                onChanged: (bool value) {
                  settingsProvider.setCheckPreRelease(value);
                },
              ),
            ],
          ),
          SettingsGroup(
            title: S.of(context).pages_settings_tag_general_initial,
            children: [
              ListTile(
                title: Text(
                  S
                      .of(context)
                      .pages_settings_tag_general_initial_reset_settings,
                ),
                trailing: const Icon(Icons.restore, size: 20),
                onTap: () => _showResetDefaultsDialog(
                  context,
                  settingsProvider,
                  playerProvider,
                  securityProvider,
                ),
              ),
              ListTile(
                title: Text(
                  S.of(context).pages_settings_tag_general_initial_reset_app,
                ),
                trailing: const Icon(Icons.delete_forever, size: 20),
                onTap: () => _showResetAppDialog(
                  context,
                  settingsProvider,
                  playerProvider,
                  securityProvider,
                ),
              ),
            ],
          ),
          SettingsGroup(
            title: S.of(context).pages_settings_tag_general_development,
            children: [
              LiquidGlassSwitchListTile(
                title: Text(
                  S.of(context).pages_settings_tag_general_development_debug,
                ),
                value: settingsProvider.debugMode,
                onChanged: (bool value) {
                  if (value) {
                    _showDebugModeWarningDialog(context, settingsProvider);
                  } else {
                    // settingsProvider.setDebugMode(false);
                    settingsProvider.resetDebugMode();
                  }
                },
              ),
              if (settingsProvider.debugMode) ...[
                ListTile(
                  title: Text(
                    S
                        .of(context)
                        .pages_settings_tag_general_development_log_level,
                  ),
                  trailing: LiquidGlassDropdown<LogLevel>(
                    value: settingsProvider.logLevel,
                    underline: const SizedBox(),
                    alignment: Alignment.centerRight,
                    onChanged: (LogLevel? newValue) {
                      if (newValue != null) {
                        settingsProvider.setLogLevel(newValue);
                      }
                    },
                    items: [
                      DropdownMenuItem(
                        value: LogLevel.verbose,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_tag_general_development_log_level_verbose,
                        ),
                      ),
                      DropdownMenuItem(
                        value: LogLevel.debug,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_tag_general_development_log_level_debug,
                        ),
                      ),
                      DropdownMenuItem(
                        value: LogLevel.info,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_tag_general_development_log_level_info,
                        ),
                      ),
                      DropdownMenuItem(
                        value: LogLevel.warning,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_tag_general_development_log_level_warning,
                        ),
                      ),
                      DropdownMenuItem(
                        value: LogLevel.error,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_tag_general_development_log_level_error,
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  title: Text(
                    S
                        .of(context)
                        .pages_settings_tag_general_development_log_export,
                  ),
                  trailing: Icon(
                    isDesktopUi ? Icons.save_alt_rounded : Icons.ios_share_rounded,
                    size: 20,
                  ),
                  onTap: () async {
                    await LogService.instance.exportLogs(context);
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showDebugModeWarningDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          S
              .of(context)
              .pages_settings_tag_general_development_log_level_warning,
        ),
        content: Text(
          S.of(context).pages_settings_tag_general_development_enable_alert,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(S.of(context).common_cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              settingsProvider.setDebugMode(true);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    S
                        .of(context)
                        .pages_settings_tag_general_development_enabled_toast,
                  ),
                ),
              );
            },
            child: Text(S.of(context).common_confirm),
          ),
        ],
      ),
    );
  }

  void _showResetDefaultsDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
    PlayerProvider playerProvider,
    SecurityProvider securityProvider,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(context).common_confirm_title),
        content: Text(
          S
              .of(context)
              .pages_settings_tag_general_initial_reset_settings_alert_message,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(S.of(context).common_cancel),
          ),
          TextButton(
            onPressed: () {
              settingsProvider.resetToDefaults();
              playerProvider.resetToDefaults();
              securityProvider.resetToDefaults();
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).common_succeed)),
              );
            },
            child: Text(S.of(context).common_confirm),
          ),
        ],
      ),
    );
  }

  void _showResetAppDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
    PlayerProvider playerProvider,
    SecurityProvider securityProvider,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(context).common_confirm_title),
        content: Text(
          S
              .of(context)
              .pages_settings_tag_general_initial_reset_app_alert_message,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(S.of(context).common_cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await settingsProvider.resetApp();
              if (context.mounted) {
                Restart.restartApp();
              }
            },
            child: Text(S.of(context).common_confirm),
          ),
        ],
      ),
    );
  }

  static const Map<String, String> _localeLabels = {
    'zh': '简体中文',
    'zh_Hant': '繁體中文（港澳臺）',
    'en': 'English',
    'ja': '日本語',
    'ko': '한국어',
    'de': 'Deutsch',
    'es': 'Español',
    'fr': 'Français',
    'pt_PT': 'Português (Portugal)',
    'pt_BR': 'Português (Brasil)',
    'ru': 'Русский',
  };

  static const List<String> _preferredLocaleOrder = [
    'zh',
    'zh_Hant',
    'en',
    'ja',
    'ko',
    'de',
    'es',
    'fr',
    'pt_BR',
    'pt_PT',
    'ru',
  ];

  static String _localeDisplayName(Locale locale) {
    final key = SettingsProvider.serializeLocale(locale);
    return _localeLabels[key] ??
        _localeLabels[locale.languageCode] ??
        key;
  }

  static List<Locale> _orderedSupportedLocales(List<Locale> supported) {
    final list = List<Locale>.from(supported);
    list.sort((a, b) {
      final idxA = _preferredLocaleOrder.indexOf(
        SettingsProvider.serializeLocale(a),
      );
      final idxB = _preferredLocaleOrder.indexOf(
        SettingsProvider.serializeLocale(b),
      );
      final orderA = idxA == -1 ? 999 : idxA;
      final orderB = idxB == -1 ? 999 : idxB;
      if (orderA != orderB) return orderA.compareTo(orderB);
      return SettingsProvider.serializeLocale(
        a,
      ).compareTo(SettingsProvider.serializeLocale(b));
    });
    return list;
  }
}
