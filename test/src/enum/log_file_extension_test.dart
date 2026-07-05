import 'package:flutter_test/flutter_test.dart';
import 'package:isolate_logger/isolate_logger.dart';

void main() {
  test(
    "logFileExtensionValue_forLog_returnsLogExtension",
    () {
      expect(LogFileExtension.log.value, equals("log"));
    },
  );

  test(
    "logFileExtensionValue_forText_returnsTxtExtension",
    () {
      expect(LogFileExtension.text.value, equals("txt"));
    },
  );
}
