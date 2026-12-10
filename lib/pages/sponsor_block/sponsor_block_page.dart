import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/models/sponsor_block/segment_type.dart';
import 'package:utopia_music/models/sponsor_block/skip_type.dart';
import 'package:utopia_music/pages/sponsor_block/slide_color_picker.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/services/sponsor_block/sponsor_block_service.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/common/liquid_glass_switch.dart';

class SponsorBlockPage extends StatefulWidget {
  const SponsorBlockPage({super.key});

  @override
  State<SponsorBlockPage> createState() => _SponsorBlockPageState();
}

class _SponsorBlockPageState extends State<SponsorBlockPage> {
  static const String _aboutUrl = 'https://github.com/hanydd/BilibiliSponsorBlock';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SponsorBlockProvider>(context, listen: false);
      if (provider.serverStatus == null) {
        provider.checkServerStatus();
      }
      if (provider.userInfo == null) {
        provider.fetchUserInfo();
      }
    });
  }

  void _showLimitDialog(BuildContext context, SponsorBlockProvider provider) {
    final l10n = S.of(context);
    final textController = TextEditingController(
      text: provider.blockLimit.toString(),
    );
    showAdaptiveConfirmDialog(
      context: context,
      title: Text(l10n.sb_min_duration),
      content: TextField(
        controller: textController,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          suffixText: 's',
          hintText: l10n.sb_input_seconds,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
      ),
      actionsBuilder: (ctx) => [
        LiquidGlassActionButton.text(
          onPressed: () => Navigator.of(ctx).pop(false),
          label: Text(l10n.common_cancel),
        ),
        LiquidGlassActionButton.primary(
          onPressed: () {
            final val = double.tryParse(textController.text);
            if (val != null && val >= 0) {
              provider.setBlockLimit(val);
            }
            Navigator.of(ctx).pop(true);
          },
          label: Text(l10n.common_confirm),
        ),
      ],
    );
  }

  void _showUserIdDialog(BuildContext context, SponsorBlockProvider provider) {
    final l10n = S.of(context);
    final textController = TextEditingController(text: provider.blockUserID);
    showAdaptiveConfirmDialog(
      context: context,
      title: Text(l10n.sb_user_id),
      content: TextField(
        controller: textController,
        autofocus: true,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(hintText: l10n.sb_user_id_hint),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]+')),
        ],
      ),
      actionsBuilder: (ctx) => [
        LiquidGlassActionButton.text(
          onPressed: () async {
            await provider.generateAndSetRandomUserId();
            if (ctx.mounted) Navigator.of(ctx).pop(true);
          },
          label: Text(l10n.sb_random),
        ),
        LiquidGlassActionButton.text(
          onPressed: () => Navigator.of(ctx).pop(false),
          label: Text(l10n.common_cancel),
        ),
        LiquidGlassActionButton.primary(
          onPressed: () {
            final text = textController.text.trim();
            if (text.length >= 30) {
              provider.setBlockUserID(text);
              Navigator.of(ctx).pop(true);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.sb_user_id_min_error)),
              );
            }
          },
          label: Text(l10n.common_confirm),
        ),
      ],
    );
  }

  void _showServerDialog(BuildContext context, SponsorBlockProvider provider) {
    final l10n = S.of(context);
    final textController = TextEditingController(text: provider.blockServer);
    showAdaptiveConfirmDialog(
      context: context,
      title: Text(l10n.sb_server_url),
      content: TextField(
        controller: textController,
        autofocus: true,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          hintText: SponsorBlockService.defaultServer,
        ),
      ),
      actionsBuilder: (ctx) => [
        LiquidGlassActionButton.text(
          onPressed: () {
            provider.resetBlockServer();
            Navigator.of(ctx).pop(true);
          },
          label: Text(l10n.common_reset),
        ),
        LiquidGlassActionButton.text(
          onPressed: () => Navigator.of(ctx).pop(false),
          label: Text(l10n.common_cancel),
        ),
        LiquidGlassActionButton.primary(
          onPressed: () {
            final text = textController.text.trim();
            if (text.isNotEmpty) {
              provider.setBlockServer(text);
            }
            Navigator.of(ctx).pop(true);
          },
          label: Text(l10n.common_confirm),
        ),
      ],
    );
  }

  void _showColorPickerDialog(
    BuildContext context,
    SponsorBlockProvider provider,
    SegmentType type,
  ) {
    final l10n = S.of(context);
    final currentColor = provider.getColor(type);
    showAdaptiveAppDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialogCard(
        maxWidth: 360,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.sb_set_color_title(type.title),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SlideColorPicker(
              color: currentColor,
              showResetBtn: true,
              onChanged: (newColor) {
                if (newColor == null) {
                  provider.resetCategoryColor(type);
                } else {
                  provider.updateCategoryColor(type, newColor);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroup(BuildContext context, {required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 4.0),
            child: Text(
              title,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          AppTheme.isLiquidGlass(context)
              ? LiquidGlassSurface(
                  borderRadius: BorderRadius.circular(22),
                  useRealLens: true,
                  child: Column(children: children),
                )
              : Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(children: children),
                ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SponsorBlockProvider>(context);
    final theme = Theme.of(context);

    final l10n = S.of(context);
    String statusText;
    Color statusColor;
    if (provider.serverStatus == null) {
      statusText = l10n.sb_status_checking;
      statusColor = theme.colorScheme.outline;
    } else if (provider.serverStatus == true) {
      statusText = l10n.sb_status_ok;
      statusColor = Colors.green;
    } else {
      statusText = l10n.sb_status_error;
      statusColor = theme.colorScheme.error;
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !AppTheme.isLiquidGlass(context),
        leading: AppTheme.isLiquidGlass(context) && Navigator.canPop(context)
            ? Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Center(
                  child: LiquidGlassIconButton(
                    size: 38,
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              )
            : null,
        title: Text(l10n.sb_title),
        actions: [
          LiquidGlassPopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.common_more,
            onSelected: (val) {
              if (val == 'reset_categories') {
                provider.resetAllCategoriesToDefault();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.sb_reset_categories_done)),
                );
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'reset_categories',
                child: Text(l10n.sb_reset_categories),
              ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: LiquidGlassScrollWrapper(
        child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        children: [
          _buildGroup(
            context,
            title: l10n.pages_settings_tag_general,
            children: [
              ListTile(
                title: Text(l10n.sb_server_status),
                subtitle: Text(l10n.sb_server_status_desc),
                trailing: Text(
                  statusText,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                onTap: provider.checkServerStatus,
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.sb_min_duration),
                subtitle: Text(l10n.sb_min_duration_desc),
                trailing: Text('${provider.blockLimit}s'),
                onTap: () => _showLimitDialog(context, provider),
              ),
              const Divider(height: 1),
              LiquidGlassSwitchListTile(
                title: Text(l10n.sb_show_skip_toast),
                subtitle: Text(l10n.sb_show_skip_toast_desc),
                value: provider.blockToast,
                onChanged: provider.setBlockToast,
              ),
              const Divider(height: 1),
              LiquidGlassSwitchListTile(
                title: Text(l10n.sb_track_skip_count),
                subtitle: Text(l10n.sb_track_skip_count_desc),
                value: provider.blockTrack,
                onChanged: provider.setBlockTrack,
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.sb_user_stats),
                subtitle: provider.isLoadingUserInfo
                    ? Text(l10n.sb_user_stats_loading)
                    : Text(provider.userInfo?.toString() ?? l10n.sb_user_stats_tap),
                onTap: provider.fetchUserInfo,
              ),
            ],
          ),

          _buildGroup(
            context,
            title: l10n.sb_categories_section,
            children: SegmentType.values.map((type) {
              final skipType = provider.getSkipType(type);
              final color = provider.getColor(type);
              final isDisable = skipType == SkipType.disable;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: GestureDetector(
                      onTap: () => _showColorPickerDialog(context, provider, type),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      type.title,
                      style: TextStyle(
                        color: isDisable ? theme.disabledColor : null,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      type.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDisable ? theme.disabledColor : theme.colorScheme.outline,
                      ),
                    ),
                    trailing: LiquidGlassPopupMenuButton<SkipType>(
                      initialValue: skipType,
                      tooltip: l10n.sb_choose_action,
                      onSelected: (val) {
                        provider.updateCategorySkipType(type, val);
                      },
                      itemBuilder: (ctx) => SkipType.values.map((item) {
                        return PopupMenuItem<SkipType>(
                          value: item,
                          child: Text(item.label),
                        );
                      }).toList(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 5.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              skipType.label,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDisable
                                    ? theme.disabledColor
                                    : theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (type != SegmentType.values.last) const Divider(height: 1),
                ],
              );
            }).toList(),
          ),

          _buildGroup(
            context,
            title: l10n.sb_advanced_section,
            children: [
              ListTile(
                title: Text(l10n.sb_user_id),
                subtitle: Text(
                  provider.blockUserID.isNotEmpty
                      ? provider.blockUserID
                      : l10n.sb_not_generated,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => _showUserIdDialog(context, provider),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.sb_server_url),
                subtitle: Text(provider.blockServer),
                onTap: () => _showServerDialog(context, provider),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.sb_about),
                subtitle: const Text(_aboutUrl),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () async {
                  final uri = Uri.parse(_aboutUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
