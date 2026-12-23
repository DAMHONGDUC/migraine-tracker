/// What a pull does on a screen that reads streams: ask again, and hold the ring long enough to be seen.
final class AppRefresh {
  static const Duration _shown = Duration(milliseconds: 350);

  static Future<void> run(void Function() invalidate) async {
    invalidate();
    await Future<void>.delayed(_shown);
  }
}
