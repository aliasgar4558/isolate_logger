import 'package:flutter_test/flutter_test.dart';
import 'package:isolate_logger/isolate_logger.dart';

void main() {
  test(
    "webNotSupportedException_toString_returnsDescriptiveMessage",
    () {
      expect(
        WebNotSupportedException().toString(),
        equals("IsolateLogger does not support web platform."),
      );
    },
  );

  test(
    "isolateLoggerNotInitializedException_toString_returnsDescriptiveMessage",
    () {
      expect(
        IsolateLoggerNotInitializedException().toString(),
        equals("IsolateLogger not yet initialized."),
      );
    },
  );
}
