import 'package:flutter/material.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';

/// Shared container shell for settings fragments supporting standalone mobile
/// routes and embedded desktop split-pane presentation.
class SettingsFragmentScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool embedded;

  const SettingsFragmentScaffold({
    super.key,
    required this.title,
    required this.body,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: body,
          ),
        ),
      );
    }

    final bool isLiquidGlass =
        !FluentTheme.isFluent(context) && AppTheme.isLiquidGlass(context);
    final bool canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !(isLiquidGlass && canPop),
        leading: (isLiquidGlass && canPop)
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
        title: Text(title),
      ),
      body: isLiquidGlass ? LiquidGlassScrollWrapper(child: body) : body,
    );
  }
}

/// Shared grouped section card for settings items, adapting automatically
/// between Material 3 surfaces and Liquid Glass styling.
class SettingsGroup extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const SettingsGroup({super.key, this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isFluent = FluentTheme.isFluent(context);
    final bool isLiquidGlass = !isFluent && AppTheme.isLiquidGlass(context);
    final fluent = FluentTheme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isFluent ? 24.0 : 16.0,
        vertical: 8.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null && title!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 2.0, bottom: 8.0, top: 4.0),
              child: Text(
                title!,
                style: TextStyle(
                  color: isFluent ? fluent.textSecondary : colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: isFluent ? 12.5 : 14,
                ),
              ),
            ),
          if (isFluent)
            Material(
              color: fluent.cardSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(fluent.radiusLarge),
                side: BorderSide(color: fluent.borderSubtle, width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (int i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: fluent.borderSubtle,
                      ),
                    children[i],
                  ],
                ],
              ),
            )
          else if (isLiquidGlass)
            LiquidGlassSurface(
              borderRadius: BorderRadius.circular(22),
              useRealLens: true,
              child: Column(children: children),
            )
          else
            Card(
              elevation: 0,
              color: colorScheme.surfaceContainerLow,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Column(children: children),
            ),
        ],
      ),
    );
  }
}
