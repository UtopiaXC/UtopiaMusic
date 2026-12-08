class DanmakuItem {
  final double time;
  final String content;
  final int color;
  final int mode;
  final String userHash;

  DanmakuItem({
    required this.time,
    required this.content,
    required this.color,
    this.mode = 1,
    this.userHash = '',
  });
}
