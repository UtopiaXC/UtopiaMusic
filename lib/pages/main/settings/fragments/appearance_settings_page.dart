import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/theme/monet_color_service.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_category_widget.dart';
import 'package:utopia_music/pages/main/settings/widgets/settings_widgets.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/common/liquid_glass_switch.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/generated/l10n.dart';

class AppearanceSettingsPage extends StatelessWidget {
  final bool? isAndroidOverride;
  final bool embedded;

  const AppearanceSettingsPage({
    super.key,
    @visibleForTesting this.isAndroidOverride,
    this.embedded = false,
  });

  bool get _isAndroid => isAndroidOverride ?? (!kIsWeb && Platform.isAndroid);

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final bool isDesktopUi = FluentTheme.isFluent(context);

    final listView = ListView(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      children: [
        SettingsGroup(
          title: S.of(context).pages_settings_appearance_global,
          children: [
            _buildThemeModeItem(context, settingsProvider, isDesktopUi),
            if (isDesktopUi) ...[
              _buildDesktopNavPositionItem(context, settingsProvider),
              _buildDesktopUiScaleItem(context, settingsProvider),
            ],
            LiquidGlassSwitchListTile(
              secondary: isDesktopUi
                  ? const Icon(Icons.layers_outlined, size: 20)
                  : null,
              title: Text(S.of(context).pages_settings_appearance_legacy_ui),
              subtitle: Text(
                S.of(context).pages_settings_appearance_legacy_ui_desc,
              ),
              value: !settingsProvider.enableMusicPlayerMode,
              onChanged: (bool value) {
                settingsProvider.setEnableMusicPlayerMode(!value);
              },
            ),
            if (_isAndroid) _buildMonetColorItem(context, settingsProvider),
            _buildColorItem(context, settingsProvider),
            _buildSongListStyleItem(context, settingsProvider),
          ],
        ),
        SettingsGroup(
          title: S.of(context).pages_settings_appearance_pages,
          children: [
            _buildStartPageItem(context, settingsProvider),
            _buildLibraryOrderItem(context),
            if (!settingsProvider.enableMusicPlayerMode)
              _buildDiscoverOrderItem(context),
          ],
        ),
        SettingsGroup(
          title: S.of(context).pages_settings_appearance_player,
          children: [
            _buildPlayerBackgroundItem(context, settingsProvider),
            LiquidGlassSwitchListTile(
              title: Text(
                S.of(context).pages_settings_appearance_always_turn_on,
              ),
              subtitle: Text(
                S
                    .of(context)
                    .pages_settings_appearance_always_turn_on_description,
              ),
              value: settingsProvider.lyricsAlwaysOn,
              onChanged: (bool value) {
                settingsProvider.setLyricsAlwaysOn(value);
              },
            ),
          ],
        ),
        if (!isDesktopUi)
          SettingsGroup(
            title: S.of(context).pages_settings_appearance_experimental,
            children: [
              LiquidGlassSwitchListTile(
                title: Text(
                  S.of(context).pages_settings_appearance_liquid_glass,
                ),
                subtitle: Text(
                  S.of(context).pages_settings_appearance_liquid_glass_desc,
                ),
                value: settingsProvider.enableLiquidGlass,
                onChanged: settingsProvider.setEnableLiquidGlass,
              ),
              if (settingsProvider.enableLiquidGlass)
                ListTile(
                  title: Text(
                    S
                        .of(context)
                        .pages_settings_appearance_liquid_glass_quality,
                  ),
                  subtitle: Text(
                    S
                        .of(context)
                        .pages_settings_appearance_liquid_glass_quality_desc,
                  ),
                  trailing: LiquidGlassDropdown<LiquidGlassQuality>(
                    value: settingsProvider.liquidGlassQuality,
                    underline: const SizedBox(),
                    alignment: Alignment.centerRight,
                    items: [
                      DropdownMenuItem(
                        value: LiquidGlassQuality.lowPower,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_appearance_liquid_glass_quality_low,
                        ),
                      ),
                      DropdownMenuItem(
                        value: LiquidGlassQuality.balanced,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_appearance_liquid_glass_quality_balanced,
                        ),
                      ),
                      DropdownMenuItem(
                        value: LiquidGlassQuality.high,
                        child: Text(
                          S
                              .of(context)
                              .pages_settings_appearance_liquid_glass_quality_high,
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.setLiquidGlassQuality(value);
                      }
                    },
                  ),
                ),
            ],
          ),
      ],
    );

    return SettingsFragmentScaffold(
      title: S.of(context).pages_settings_tag_appearance,
      embedded: embedded,
      body: listView,
    );
  }

  Widget _buildThemeModeItem(
    BuildContext context,
    SettingsProvider provider,
    bool isDesktopUi,
  ) {
    if (isDesktopUi) {
      return ListTile(
        leading: const Icon(Icons.contrast_outlined, size: 20),
        title: Text(S.of(context).pages_settings_appearance_dark_mode),
        trailing: FluentSegmentedControl<ThemeMode>(
          value: provider.themeMode,
          onChanged: provider.setThemeMode,
          items: [
            FluentSegmentItem(
              value: ThemeMode.system,
              label: S.of(context).pages_settings_appearance_dark_mode_system,
            ),
            FluentSegmentItem(
              value: ThemeMode.light,
              label: S.of(context).pages_settings_appearance_dark_mode_light,
            ),
            FluentSegmentItem(
              value: ThemeMode.dark,
              label: S.of(context).pages_settings_appearance_dark_mode_dark,
            ),
          ],
        ),
      );
    }
    return ListTile(
      title: Text(S.of(context).pages_settings_appearance_dark_mode),
      trailing: LiquidGlassDropdown<ThemeMode>(
        value: provider.themeMode,
        underline: const SizedBox(),
        alignment: Alignment.centerRight,
        items: [
          DropdownMenuItem(
            value: ThemeMode.system,
            child: Text(
              S.of(context).pages_settings_appearance_dark_mode_system,
            ),
          ),
          DropdownMenuItem(
            value: ThemeMode.light,
            child: Text(
              S.of(context).pages_settings_appearance_dark_mode_light,
            ),
          ),
          DropdownMenuItem(
            value: ThemeMode.dark,
            child: Text(S.of(context).pages_settings_appearance_dark_mode_dark),
          ),
        ],
        onChanged: (value) {
          if (value != null) provider.setThemeMode(value);
        },
      ),
    );
  }

  Widget _buildDesktopNavPositionItem(
    BuildContext context,
    SettingsProvider provider,
  ) {
    return ListTile(
      leading: const Icon(Icons.view_sidebar_outlined, size: 20),
      title: Text(S.of(context).desktop_nav_position),
      subtitle: Text(S.of(context).desktop_nav_position_desc),
      trailing: FluentSegmentedControl<DesktopNavPosition>(
        value: provider.desktopNavPosition,
        onChanged: provider.setDesktopNavPosition,
        items: [
          FluentSegmentItem(
            value: DesktopNavPosition.side,
            icon: Icons.dock_outlined,
            label: S.of(context).desktop_nav_position_side,
          ),
          FluentSegmentItem(
            value: DesktopNavPosition.top,
            icon: Icons.web_asset_outlined,
            label: S.of(context).desktop_nav_position_top,
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopUiScaleItem(
    BuildContext context,
    SettingsProvider provider,
  ) {
    final pct = (provider.desktopUiScale * 100).round();
    return ListTile(
      leading: const Icon(Icons.zoom_in_outlined, size: 20),
      title: Text(S.of(context).desktop_ui_scale),
      subtitle: Text(S.of(context).desktop_ui_scale_desc),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 130,
            child: Slider(
              value: provider.desktopUiScale,
              min: 0.8,
              max: 1.5,
              divisions: 14,
              onChanged: provider.setDesktopUiScale,
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$pct%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FluentButton(
            onPressed: (provider.desktopUiScale - 1.0).abs() < 0.01
                ? null
                : () => provider.setDesktopUiScale(1.0),
            child: Text(S.of(context).desktop_ui_scale_reset),
          ),
        ],
      ),
    );
  }

  Widget _buildSongListStyleItem(
    BuildContext context,
    SettingsProvider provider,
  ) {
    return ListTile(
      title: Text(S.of(context).pages_settings_appearance_track_list_style),
      trailing: LiquidGlassDropdown<SongListStyle>(
        value: provider.songListStyle,
        underline: const SizedBox(),
        alignment: Alignment.centerRight,
        items: [
          DropdownMenuItem(
            value: SongListStyle.cardGrid,
            child: Text(
              S.of(context).pages_settings_appearance_track_list_style_grid,
            ),
          ),
          DropdownMenuItem(
            value: SongListStyle.cardList,
            child: Text(
              S.of(context).pages_settings_appearance_track_list_style_card,
            ),
          ),
          DropdownMenuItem(
            value: SongListStyle.seamlessList,
            child: Text(
              S.of(context).pages_settings_appearance_track_list_style_seamless,
            ),
          ),
        ],
        onChanged: (value) {
          if (value != null) provider.setSongListStyle(value);
        },
      ),
    );
  }

  Widget _buildMonetColorItem(BuildContext context, SettingsProvider provider) {
    return LiquidGlassSwitchListTile(
      title: Text(S.of(context).pages_settings_appearance_monet_color),
      subtitle: Text(S.of(context).pages_settings_appearance_monet_color_desc),
      value: provider.enableMonetColor,
      onChanged: provider.setEnableMonetColor,
    );
  }

  Widget _buildColorItem(BuildContext context, SettingsProvider provider) {
    final bool monetActive =
        _isAndroid && provider.isMonetColorActive && MonetColorService.isAvailable;
    final bool disabled = monetActive;
    final Color previewColor = monetActive
        ? Theme.of(context).colorScheme.primary
        : provider.seedColor;

    return ListTile(
      enabled: !disabled,
      title: Text(S.of(context).pages_settings_appearance_theme_color),
      subtitle: monetActive
          ? Text(S.of(context).pages_settings_appearance_monet_active)
          : null,
      trailing: GestureDetector(
        onTap: disabled ? null : () => _showColorPicker(context, provider),
        child: Opacity(
          opacity: disabled ? 0.45 : 1.0,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: previewColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerBackgroundItem(
    BuildContext context,
    SettingsProvider provider,
  ) {
    return ListTile(
      title: Text(S.of(context).pages_settings_appearance_player_background),
      subtitle: Text(
        S.of(context).pages_settings_appearance_player_background_description,
      ),
      trailing: LiquidGlassDropdown<String>(
        value: provider.playerBackgroundMode,
        underline: const SizedBox(),
        alignment: Alignment.centerRight,
        items: [
          DropdownMenuItem(
            value: 'none',
            child: Text(
              S.of(context).pages_settings_appearance_player_background_none,
            ),
          ),
          DropdownMenuItem(
            value: 'gradient',
            child: Text(
              S
                  .of(context)
                  .pages_settings_appearance_player_background_gradient,
            ),
          ),
          DropdownMenuItem(
            value: 'blur',
            child: Text(
              S.of(context).pages_settings_appearance_player_background_blur,
            ),
          ),
          DropdownMenuItem(
            value: 'gaussian_blur',
            child: Text(
              S
                  .of(context)
                  .pages_settings_appearance_player_background_gaussian_blur,
            ),
          ),
        ],
        onChanged: (value) {
          if (value != null) provider.setPlayerBackgroundMode(value);
        },
      ),
    );
  }

  Widget _buildStartPageItem(BuildContext context, SettingsProvider provider) {
    return ListTile(
      title: Text(S.of(context).pages_settings_appearance_startup_page),
      trailing: LiquidGlassDropdown<int>(
        value: provider.startPageIndex,
        underline: const SizedBox(),
        alignment: Alignment.centerRight,
        items: [
          DropdownMenuItem(
            value: 0,
            child: Text(
              S.of(context).pages_settings_appearance_startup_page_discover,
            ),
          ),
          DropdownMenuItem(
            value: 1,
            child: Text(
              S.of(context).pages_settings_appearance_startup_page_library,
            ),
          ),
        ],
        onChanged: (value) {
          if (value != null) provider.setStartPageIndex(value);
        },
      ),
    );
  }

  Widget _buildLibraryOrderItem(BuildContext context) {
    return ListTile(
      title: Text(
        S.of(context).pages_settings_appearance_startup_page_library_order,
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => _showLibraryOrderDialog(context),
    );
  }

  Widget _buildDiscoverOrderItem(BuildContext context) {
    return ListTile(
      title: Text(
        S.of(context).pages_settings_appearance_startup_page_discover_order,
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => _showDiscoverOrderDialog(context),
    );
  }

  void _showColorPicker(BuildContext context, SettingsProvider provider) {
    Color pickerColor = provider.seedColor;
    showAdaptiveAppDialog(
      context: context,
      builder: (dialogContext) => LiquidGlassDialogCard(
        maxWidth: 360,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              S.of(dialogContext).pages_settings_appearance_pickup_color,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: ColorPicker(
                  pickerColor: pickerColor,
                  onColorChanged: (color) {
                    pickerColor = color;
                  },
                  pickerAreaHeightPercent: 0.8,
                  enableAlpha: false,
                  displayThumbColor: true,
                  paletteType: PaletteType.hsvWithHue,
                  labelTypes: const [],
                  pickerAreaBorderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(2.0),
                    topRight: Radius.circular(2.0),
                  ),
                  hexInputBar: true,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                LiquidGlassActionButton.text(
                  onPressed: () => Navigator.pop(dialogContext),
                  label: Text(S.of(dialogContext).common_cancel),
                ),
                const SizedBox(width: 8),
                LiquidGlassActionButton.primary(
                  onPressed: () {
                    provider.setSeedColor(pickerColor);
                    Navigator.pop(dialogContext);
                  },
                  label: Text(S.of(dialogContext).common_confirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLibraryOrderDialog(BuildContext context) {
    showAdaptiveAppDialog(
      context: context,
      builder: (context) => const _LibraryOrderDialog(),
    );
  }

  void _showDiscoverOrderDialog(BuildContext context) {
    showAdaptiveAppDialog(
      context: context,
      builder: (context) => const _DiscoverOrderDialog(),
    );
  }
}

class _LibraryOrderDialog extends StatelessWidget {
  const _LibraryOrderDialog();

  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();

    return LiquidGlassDialogCard(
      maxWidth: 400,
      maxHeight: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              S.of(context).pages_settings_appearance_startup_page_library_order,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<LibraryProvider>(
              builder: (context, libraryProvider, child) {
                return Scrollbar(
                  controller: scrollController,
                  thumbVisibility: false,
                  interactive: true,
                  thickness: 6,
                  radius: const Radius.circular(3),
                  child: ReorderableListView.builder(
                    scrollController: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: libraryProvider.categoryOrder.length,
                    onReorder: libraryProvider.updateOrder,
                    itemBuilder: (context, index) {
                      final type = libraryProvider.categoryOrder[index];
                      final isHidden =
                          libraryProvider.hiddenCategories.contains(type);
                      String title = '';
                      switch (type) {
                        case PlaylistCategoryType.favorites:
                          title = S
                              .of(context)
                              .pages_settings_appearance_startup_page_library_order_folder;
                          break;
                        case PlaylistCategoryType.collections:
                          title = S
                              .of(context)
                              .pages_settings_appearance_startup_page_library_order_collection;
                          break;
                        case PlaylistCategoryType.parts:
                          title = S.of(context).common_parts;
                          break;
                        case PlaylistCategoryType.local:
                          title = S
                              .of(context)
                              .pages_settings_appearance_startup_page_library_order_songlist;
                          break;
                      }
                      return ListTile(
                        key: ValueKey(type),
                        title: Text(
                          title,
                          style: TextStyle(
                            color: isHidden
                                ? Theme.of(context).disabledColor
                                : null,
                            decoration:
                                isHidden ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LiquidGlassIconButton(
                              size: 36,
                              icon: Icon(
                                isHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                              ),
                              onPressed: () => _showVisibilityDialog(
                                context,
                                libraryProvider,
                                type,
                                isHidden,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.drag_handle),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                LiquidGlassActionButton.text(
                  onPressed: () => Navigator.pop(context),
                  label: Text(S.of(context).common_close),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showVisibilityDialog(
    BuildContext context,
    LibraryProvider provider,
    PlaylistCategoryType type,
    bool isHidden,
  ) {
    showAdaptiveConfirmDialog(
      context: context,
      title: Text(
        isHidden
            ? S
                .of(context)
                .pages_settings_appearance_startup_page_library_order_show
            : S
                .of(context)
                .pages_settings_appearance_startup_page_library_order_hide,
      ),
      content: Text(
        isHidden
            ? S
                .of(context)
                .pages_settings_appearance_startup_page_library_order_show_ask
            : S
                .of(context)
                .pages_settings_appearance_startup_page_library_order_hide_ask,
      ),
      actionsBuilder: (dialogContext) => [
        LiquidGlassActionButton.text(
          onPressed: () => Navigator.pop(dialogContext),
          label: Text(S.of(dialogContext).common_cancel),
        ),
        LiquidGlassActionButton.primary(
          onPressed: () {
            provider.toggleCategoryVisibility(type);
            Navigator.pop(dialogContext);
          },
          label: Text(S.of(dialogContext).common_confirm),
        ),
      ],
    );
  }
}

class _DiscoverOrderDialog extends StatelessWidget {
  const _DiscoverOrderDialog();

  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();

    return LiquidGlassDialogCard(
      maxWidth: 400,
      maxHeight: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              S.of(context).pages_settings_appearance_startup_page_discover_order,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<DiscoverProvider>(
              builder: (context, discoverProvider, child) {
                return Scrollbar(
                  controller: scrollController,
                  thumbVisibility: false,
                  interactive: true,
                  thickness: 6,
                  radius: const Radius.circular(3),
                  child: ReorderableListView.builder(
                    scrollController: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: discoverProvider.categoryOrder.length,
                    onReorder: discoverProvider.updateOrder,
                    itemBuilder: (context, index) {
                      final type = discoverProvider.categoryOrder[index];
                      final isHidden =
                          discoverProvider.hiddenCategories.contains(type);
                      final String title = _getCategoryTitle(context, type);

                      return ListTile(
                        key: ValueKey(type),
                        title: Text(
                          title,
                          style: TextStyle(
                            color: isHidden
                                ? Theme.of(context).disabledColor
                                : null,
                            decoration:
                                isHidden ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LiquidGlassIconButton(
                              size: 36,
                              icon: Icon(
                                isHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                              ),
                              onPressed: () => _showVisibilityDialog(
                                context,
                                discoverProvider,
                                type,
                                isHidden,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.drag_handle),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                LiquidGlassActionButton.text(
                  onPressed: () => Navigator.pop(context),
                  label: Text(S.of(context).common_close),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryTitle(BuildContext context, DiscoverCategoryType type) {
    switch (type) {
      case DiscoverCategoryType.recommend:
        return S.of(context).common_recommend;
      case DiscoverCategoryType.feed:
        return S.of(context).pages_discover_tag_feed;
      case DiscoverCategoryType.history:
        return S.of(context).common_history;
      case DiscoverCategoryType.subscribe:
        return S.of(context).common_subscribe;
      case DiscoverCategoryType.live:
        return S.of(context).pages_discover_tag_live;
      case DiscoverCategoryType.rank:
        return S.of(context).pages_discover_tag_ranking;
      case DiscoverCategoryType.musicRank:
        return S.of(context).pages_discover_tag_ranking_category_music;
      case DiscoverCategoryType.kichikuRank:
        return S.of(context).pages_discover_tag_ranking_category_kichiku;
    }
  }

  void _showVisibilityDialog(
    BuildContext context,
    DiscoverProvider provider,
    DiscoverCategoryType type,
    bool isHidden,
  ) {
    showAdaptiveConfirmDialog(
      context: context,
      title: Text(
        isHidden
            ? S
                .of(context)
                .pages_settings_appearance_startup_page_library_order_show
            : S
                .of(context)
                .pages_settings_appearance_startup_page_library_order_hide,
      ),
      content: Text(
        isHidden
            ? S
                .of(context)
                .pages_settings_appearance_startup_page_discover_order_show_ask
            : S
                .of(context)
                .pages_settings_appearance_startup_page_discover_order_hide_ask,
      ),
      actionsBuilder: (dialogContext) => [
        LiquidGlassActionButton.text(
          onPressed: () => Navigator.pop(dialogContext),
          label: Text(S.of(dialogContext).common_cancel),
        ),
        LiquidGlassActionButton.primary(
          onPressed: () {
            provider.toggleCategoryVisibility(type);
            Navigator.pop(dialogContext);
          },
          label: Text(S.of(dialogContext).common_confirm),
        ),
      ],
    );
  }
}
