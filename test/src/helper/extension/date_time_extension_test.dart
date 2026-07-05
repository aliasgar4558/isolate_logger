import 'package:flutter_test/flutter_test.dart';
import 'package:isolate_logger/src/helper/extension/date_time_extension.dart';

void main() {
  group("isValid tests", () {
    test(
      "isValid_whenDateIsNull_shallReturnFalse",
      () {
        DateTime? nullDate;
        final result = nullDate.isValid;
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "isValid_whenDateIsValid_shallReturnTrue",
      () {
        DateTime? validDate = DateTime(2023);
        final result = validDate.isValid;
        expect(result, isA<bool>());
        expect(result, isTrue);
      },
    );
  });

  group("equalsTo tests", () {
    test(
      "equalsTo_whenOtherDateIsNull_returnsFalse",
      () {
        final result = DateTime(2023).equalsTo(null);
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "equalsTo_whenOtherDateIsSmaller_returnsFalse",
      () {
        final result = DateTime(2023).equalsTo(DateTime(1000));
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "equalsTo_whenOtherDateIsGreater_returnsFalse",
      () {
        final result = DateTime(2023).equalsTo(DateTime(3000));
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "equalsTo_whenOtherDateIsEqual_returnsTrue",
      () {
        final value = DateTime(2023);
        final result = value.equalsTo(value);
        expect(result, isA<bool>());
        expect(result, isTrue);
      },
    );

    test(
      "equalsTo_whenSameDayDifferentTimes_returnsTrue",
      () {
        final result = DateTime(2023, 5, 10, 0, 0, 0, 1).equalsTo(
          DateTime(2023, 5, 10, 23, 59, 59, 999),
        );
        expect(result, isA<bool>());
        expect(result, isTrue);
      },
    );

    test(
      "equalsTo_whenOneMillisecondApartAcrossMidnight_returnsFalse",
      () {
        final result = DateTime(2023, 5, 10, 23, 59, 59, 999).equalsTo(
          DateTime(2023, 5, 11),
        );
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "equalsTo_whenOnlyMonthDiffers_returnsFalse",
      () {
        final result = DateTime(2023, 5, 10).equalsTo(DateTime(2023, 6, 10));
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "equalsTo_whenOnlyDayDiffers_returnsFalse",
      () {
        final result = DateTime(2023, 5, 10).equalsTo(DateTime(2023, 5, 11));
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "equalsTo_whenReceiverIsNull_returnsFalse",
      () {
        DateTime? nullDate;
        final result = nullDate.equalsTo(DateTime(2023));
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );
  });

  group("isEqualOrSmallerThan tests", () {
    test(
      "isEqualOrSmallerThan_whenOtherDateIsNull_returnsFalse",
      () {
        final result = DateTime(2023).isEqualOrSmallerThan(null);
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "isEqualOrSmallerThan_whenOtherDateIsSmaller_returnsTrue",
      () {
        final result = DateTime(2023).isEqualOrSmallerThan(
          DateTime(1000),
        );
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "isEqualOrSmallerThan_whenOtherDateIsGreater_returnsFalse",
      () {
        final result = DateTime(2023).isEqualOrSmallerThan(
          DateTime(3000),
        );
        expect(result, isA<bool>());
        expect(result, isTrue);
      },
    );

    test(
      "isEqualOrSmallerThan_whenOtherDateIsEqual_returnsTrue",
      () {
        final value = DateTime(2023);
        final result = value.isEqualOrSmallerThan(value);
        expect(result, isA<bool>());
        expect(result, isTrue);
      },
    );

    test(
      "isEqualOrSmallerThan_whenReceiverIsNull_returnsFalse",
      () {
        DateTime? nullDate;
        final result = nullDate.isEqualOrSmallerThan(DateTime(2023));
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );

    test(
      "isEqualOrSmallerThan_whenThisIsLaterOnSameDay_returnsTrue",
      () {
        // "Equal" means same calendar day, so an instant strictly after the
        // other but on the same day still counts as "equal or smaller".
        final result = DateTime(2023, 5, 10, 18).isEqualOrSmallerThan(
          DateTime(2023, 5, 10, 6),
        );
        expect(result, isA<bool>());
        expect(result, isTrue);
      },
    );

    test(
      "isEqualOrSmallerThan_whenThisIsJustAfterMidnightNextDay_returnsFalse",
      () {
        final result = DateTime(2023, 5, 11, 0, 0, 0, 1).isEqualOrSmallerThan(
          DateTime(2023, 5, 10, 23, 59, 59, 999),
        );
        expect(result, isA<bool>());
        expect(result, isFalse);
      },
    );
  });
}
