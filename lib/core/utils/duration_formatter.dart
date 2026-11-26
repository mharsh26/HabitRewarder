/// Formatting utilities for durations stored internally as integer seconds.
abstract final class DurationFormatter {
  /// Formats a duration in seconds without a leading sign, e.g. `1h 20m` or `45s`.
  static String formatUnsigned(int totalSeconds, {bool includeSeconds = true}) {
    final abs = totalSeconds.abs();
    final hours = abs ~/ 3600;
    final minutes = (abs % 3600) ~/ 60;
    final seconds = abs % 60;

    final parts = <String>[];
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0 || (hours > 0 && seconds > 0)) parts.add('${minutes}m');
    if (includeSeconds && (seconds > 0 || parts.isEmpty)) {
      parts.add('${seconds}s');
    } else if (parts.isEmpty) {
      parts.add('0m');
    }
    return parts.join(' ');
  }

  /// Formats a signed balance or delta in seconds, e.g. `+20m`, `-15m 30s`, or `0s`.
  static String formatSigned(
    int totalSeconds, {
    bool includePlusForPositive = true,
    bool includeSeconds = true,
  }) {
    if (totalSeconds == 0) {
      return includeSeconds ? '0s' : '0m';
    }
    final prefix = totalSeconds < 0
        ? '-'
        : (includePlusForPositive ? '+' : '');
    return '$prefix${formatUnsigned(totalSeconds, includeSeconds: includeSeconds)}';
  }

  /// Formats an elapsed duration as `HH:MM:SS` or `MM:SS` for live timer displays.
  static String formatClock(int totalSeconds) {
    final abs = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = abs ~/ 3600;
    final minutes = (abs % 3600) ~/ 60;
    final seconds = abs % 60;

    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      final hh = hours.toString().padLeft(2, '0');
      return '$hh:$mm:$ss';
    }
    return '$mm:$ss';
  }
}
