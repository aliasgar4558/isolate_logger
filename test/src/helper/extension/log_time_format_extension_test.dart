import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:isolate_logger/src/enum/log_time_format.dart';
import 'package:isolate_logger/src/helper/extension/log_time_format_extension.dart';

void main() {
  test(
    "formatTimeLog_whenUserFriendlyFormatChosen_matchesExpectedPattern",
    () {
      final before = DateTime.now();
      final result = LogTimeFormat.userFriendly.formatTimeLog;
      final after = DateTime.now();

      expect(result, isA<String>());
      expect(result, isNotNull);
      expect(
        result,
        matches(RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d{3}$')),
      );

      // The formatted value must represent an instant within the call window.
      // The format truncates to milliseconds, so floor `before` to the same
      // precision for the lower bound.
      final parsed = DateFormat("yyyy-MM-dd HH:mm:ss.SSS").parse(result);
      final beforeFlooredToMillis = DateTime.fromMillisecondsSinceEpoch(
        before.millisecondsSinceEpoch,
      );
      expect(parsed.isBefore(beforeFlooredToMillis), isFalse);
      expect(parsed.isAfter(after), isFalse);
    },
  );

  test(
    "formatTimeLog_whenTimestampFormatChosen_isEpochMillisWithinCallWindow",
    () {
      final before = DateTime.now();
      final result = LogTimeFormat.timestamp.formatTimeLog;
      final after = DateTime.now();

      expect(result, isA<String>());
      expect(result, isNotNull);
      expect(result, matches(RegExp(r'^\d{13}$')));

      final timestamp = int.parse(result);
      expect(timestamp, greaterThanOrEqualTo(before.millisecondsSinceEpoch));
      expect(timestamp, lessThanOrEqualTo(after.millisecondsSinceEpoch));
    },
  );
}
