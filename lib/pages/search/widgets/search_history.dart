import 'package:flutter/material.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

class SearchHistory extends StatelessWidget {
  final List<String> history;
  final Function(String) onSearch;
  final Function(String) onDelete;
  final VoidCallback onClear;

  const SearchHistory({
    super.key,
    required this.history,
    required this.onSearch,
    required this.onDelete,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.of(context).weight_search_label_serach_history,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              InkWell(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(S.of(context).common_confirm_title),
                      content: Text(
                        S
                            .of(context)
                            .weight_search_label_confirm_clean_history_message,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(S.of(context).common_cancel),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onClear();
                          },
                          child: Text(S.of(context).common_clean),
                        ),
                      ],
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          constraints: const BoxConstraints(maxHeight: 200),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: history.map<Widget>((keyword) {
                  final bool isGlass =
                      !FluentTheme.isFluent(context) &&
                      AppTheme.isLiquidGlass(context);
                  final bool isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  return InputChip(
                    label: Text(keyword),
                    avatar: const Icon(Icons.history, size: 16),
                    onPressed: () => onSearch(keyword),
                    onDeleted: () => onDelete(keyword),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      color: isGlass
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    backgroundColor: isGlass
                        ? (isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.white.withValues(alpha: 0.52))
                        : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.5),
                    side: isGlass
                        ? BorderSide(
                            color: Colors.white.withValues(
                              alpha: isDark ? 0.22 : 0.78,
                            ),
                            width: 0.85,
                          )
                        : BorderSide.none,
                    shape: isGlass
                        ? const StadiumBorder()
                        : RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
