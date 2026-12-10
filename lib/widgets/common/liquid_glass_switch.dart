import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// iOS 26 Liquid Glass toggle switch powered by `liquid_glass_easy`.
class LiquidGlassSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const LiquidGlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool enabled = onChanged != null;
    final Color inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.20)
        : Colors.black.withValues(alpha: 0.14);

    final Widget sw = lge.LiquidGlassSwitch(
      value: value,
      onChanged: onChanged ?? (_) {},
      activeColor: const Color(0xFF34C759),
      inactiveColor: inactiveColor,
      reserveSwellRoom: false,
    );

    if (!enabled) {
      return IgnorePointer(child: Opacity(opacity: 0.45, child: sw));
    }
    return sw;
  }
}

/// Drop-in replacement for [SwitchListTile] that renders the iOS 26
/// [LiquidGlassSwitch] when Liquid Glass theme is active on mobile and falls
/// back to standard Material [SwitchListTile] or Fluent switch on desktop.
class LiquidGlassSwitchListTile extends StatelessWidget {
  final Widget? title;
  final Widget? subtitle;
  final Widget? secondary;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsetsGeometry? contentPadding;
  final bool? dense;

  const LiquidGlassSwitchListTile({
    super.key,
    this.title,
    this.subtitle,
    this.secondary,
    required this.value,
    required this.onChanged,
    this.contentPadding,
    this.dense,
  });

  @override
  Widget build(BuildContext context) {
    if (FluentTheme.isFluent(context)) {
      final fluent = FluentTheme.of(context);
      return InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(fluent.radiusMedium),
        child: Padding(
          padding:
              contentPadding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (secondary != null) ...[secondary!, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: fluent.textPrimary,
                        ),
                        child: title!,
                      ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 12,
                          color: fluent.textSecondary,
                        ),
                        child: subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      );
    }
    if (!AppTheme.isLiquidGlass(context)) {
      return SwitchListTile(
        title: title,
        subtitle: subtitle,
        secondary: secondary,
        value: value,
        onChanged: onChanged,
        contentPadding: contentPadding,
        dense: dense,
      );
    }

    return ListTile(
      leading: secondary,
      title: title,
      subtitle: subtitle,
      contentPadding: contentPadding,
      dense: dense,
      trailing: Padding(
        padding: const EdgeInsets.only(right: 2),
        child: LiquidGlassSwitch(value: value, onChanged: onChanged),
      ),
      onTap: onChanged == null ? null : () => onChanged!(!value),
    );
  }
}
