import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/connection/user/user.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/user/space_sheet.dart';
import 'package:utopia_music/widgets/user/user_list_item.dart';
import 'package:utopia_music/widgets/login/login_dialog.dart';
import 'package:utopia_music/generated/l10n.dart';

class SubscribeFragment extends StatefulWidget {
  final ScrollController scrollController;
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final Widget? headerWidget;

  const SubscribeFragment({
    super.key,
    required this.scrollController,
    required this.refreshIndicatorKey,
    this.headerWidget,
  });

  @override
  State<SubscribeFragment> createState() => _SubscribeFragmentState();
}

class _SubscribeFragmentState extends State<SubscribeFragment>
    with AutomaticKeepAliveClientMixin {
  final UserApi _userApi = UserApi();
  List<dynamic> _users = [];
  bool _isLoading = false;
  int _page = 1;
  bool _hasMore = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isLoggedIn) {
      _loadData();
    }
  }

  Future<void> _loadData({bool refresh = false}) async {
    if (_isLoading) return;
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _users = [];
    }
    if (!_hasMore) return;

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final mid = authProvider.userInfo?.mid ?? 0;

    if (mid == 0) {
      setState(() => _isLoading = false);
      return;
    }

    final list = await _userApi.getFollowings(mid, _page);
    if (mounted) {
      if (list.isEmpty) {
        _hasMore = false;
      } else {
        _users.addAll(list);
        _page++;
      }
      setState(() => _isLoading = false);
    }
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoginDialog(),
    ).then((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isLoggedIn) {
        _loadData(refresh: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isLoggedIn) {
          final double floatingTop = FloatingHeaderInset.of(context);
          final prompt = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.no_accounts, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(S.of(context).pages_discover_subscribe_not_logged_in),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: _showLoginDialog,
                  child: Text(S.of(context).pages_library_category_login),
                ),
              ],
            ),
          );
          if (widget.headerWidget == null) return prompt;
          return Column(
            children: [
              SizedBox(height: floatingTop),
              widget.headerWidget!,
              Expanded(child: prompt),
            ],
          );
        }

        final double floatingTop = FloatingHeaderInset.of(context);
        final bool hasHeader = widget.headerWidget != null;
        return RefreshIndicator(
          key: widget.refreshIndicatorKey,
          edgeOffset: floatingTop,
          onRefresh: () => _loadData(refresh: true),
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.pixels >=
                  notification.metrics.maxScrollExtent - 200) {
                _loadData();
              }
              return false;
            },
            child: Scrollbar(
              controller: widget.scrollController,
              thumbVisibility: false,
              interactive: true,
              thickness: 6,
              radius: const Radius.circular(3),
              child: ListView.builder(
                controller: widget.scrollController,
                padding: EdgeInsets.only(top: floatingTop, bottom: 120),
                itemCount: _users.length + 1 + (hasHeader ? 1 : 0),
                itemBuilder: (context, index) {
                  if (hasHeader) {
                    if (index == 0) return widget.headerWidget!;
                    index -= 1;
                  }
                  if (index == _users.length) {
                    if (_isLoading) {
                      return const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    } else if (!_hasMore) {
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Center(
                          child: Text(
                            S.of(context).common_at_bottom,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      );
                    } else {
                      return const SizedBox(height: 60);
                    }
                  }

                  final user = _users[index];
                  return UserListItem(
                    avatarUrl: user['face'] ?? '',
                    name: user['uname'] ?? '',
                    subtitle: user['sign'] ?? '',
                    useCardStyle: true,
                    onTap: () {
                      showAdaptiveSheetOrDialog(
                        context: context,
                        desktopTitle: user['uname']?.toString(),
                        maxWidth: 680,
                        maxHeight: 680,
                        mobileMinChildSize: 0.72,
                        builder: (context) => SpaceSheet(mid: user['mid']),
                        mobileScrollableBuilder: (context, sc) => SpaceSheet(
                          mid: user['mid'],
                          scrollController: sc,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
