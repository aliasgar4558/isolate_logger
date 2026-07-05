import 'package:flutter_test/flutter_test.dart';
import 'package:isolate_logger/isolate_logger.dart';
import 'package:isolate_logger/src/enum/log_type.dart';
import 'package:isolate_logger/src/logger_utility.dart';
import 'package:isolate_logger/src/services/log_service.dart';
import 'package:mocktail/mocktail.dart';

import '../app_mocks.dart';

void main() {
  late ILogService logService;
  late LoggerUtility loggerUtilitySUT;

  setUpAll(() {
    logService = MockLogService();
    loggerUtilitySUT = LoggerUtility(
      logService: logService,
    );

    registerFallbackValue(LogsExportType.all);
  });

  test(
    "logMessage_calledBeforeInitialising_throwsSpecificException",
    () {
      expectLater(
        () => loggerUtilitySUT.logMessage(
          type: LogType.info,
          tag: "tag",
          message: "message",
        ),
        throwsA(isA<IsolateLoggerNotInitializedException>()),
      );
    },
  );

  test(
    "initLogger_whenInitialized_serviceShallBeInitializedAndDefaultValuesShallBeIntact",
    () async {
      await loggerUtilitySUT.initLogger();
      expect(logService, isNotNull);
      expect(loggerUtilitySUT, isNotNull);
    },
  );

  group("logMessage test", () {
    test(
      "logMessage_toCallForLoggingInfoAndDoNotWantLogIntoFile_logServiceNotCalled",
      () async {
        loggerUtilitySUT.initLogger(
          logIntoFile: false,
        );

        loggerUtilitySUT.logMessage(
          type: LogType.info,
          tag: "tag",
          message: "message",
        );

        verifyNever(
          () => logService.log(
            fileName: any(named: "fileName"),
            message: any(named: "message"),
          ),
        );
      },
    );

    test(
      "logMessage_toCallForLoggingWarningAndDoNotWantLogIntoFile_logServiceNotCalled",
      () async {
        loggerUtilitySUT.logMessage(
          type: LogType.warning,
          tag: "tag",
          message: "message",
        );

        verifyNever(
          () => logService.log(
            fileName: any(named: "fileName"),
            message: any(named: "message"),
          ),
        );
      },
    );

    test(
      "logMessage_toCallForLoggingErrorAndDoNotWantLogIntoFile_completesTheProcess",
      () async {
        expect(
          loggerUtilitySUT.logMessage(
            type: LogType.error,
            tag: "tag",
            message: "message",
            subTag: "subTag",
            stackTrace: StackTrace.fromString("fake-string"),
          ),
          completes,
        );
      },
    );

    test(
      "logMessage_toCallForLoggingSevereAndDoNotWantLogIntoFile_completesTheProcess",
      () async {
        expect(
          loggerUtilitySUT.logMessage(
            type: LogType.severe,
            tag: "tag",
            message: "message",
            subTag: "subTag",
            stackTrace: StackTrace.current,
          ),
          completes,
        );
      },
    );

    test(
      "logMessage_toCallForLoggingInfoAndDoWantLogIntoFile_completesTheProcess",
      () async {
        loggerUtilitySUT.initLogger(
          logIntoFile: true,
        );
        expect(
          loggerUtilitySUT.logMessage(
            type: LogType.info,
            tag: "tag",
            message: "message",
          ),
          completes,
        );
      },
    );

    test(
      "logMessage_toCallForLoggingWarningAndDoWantLogIntoFile_completesTheProcess",
      () async {
        loggerUtilitySUT.initLogger(
          logIntoFile: true,
        );
        expect(
          loggerUtilitySUT.logMessage(
            type: LogType.warning,
            tag: "tag",
            message: "message",
          ),
          completes,
        );
      },
    );
  });

  group("logIntoCustomFile test", () {
    test(
      "logIntoCustomFile_calledBeforeInitialising_throwsSpecificException",
      () {
        final freshUtility = LoggerUtility(logService: logService);
        expect(
          () => freshUtility.logIntoCustomFile(
            filePath: "service_info/login_api_123.log",
            message: "message",
          ),
          throwsA(isA<IsolateLoggerNotInitializedException>()),
        );
      },
    );

    test(
      "logIntoCustomFile_withEmptyFilePath_throwsArgumentError",
      () async {
        await loggerUtilitySUT.initLogger();
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "  /  ",
            message: "message",
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      "logIntoCustomFile_withPathTraversalSegments_throwsArgumentError",
      () {
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "../outside/file.log",
            message: "message",
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      "logIntoCustomFile_withValidRelativePath_completesNormally",
      () {
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "/service_info/login_api_123.log",
            message: "message",
          ),
          returnsNormally,
        );
      },
    );
  });

  test(
    "clearAllLogs_whenCalled_shallCallServiceMethodToClearLogs",
    () async {
      when(
        () => logService.clearAllLogs(),
      ).thenAnswer((_) => Future.value());

      await loggerUtilitySUT.clearAllLogs();

      verify(
        () => logService.clearAllLogs(),
      ).called(1);
    },
  );

  test(
    "exportLogs_whenCalledAndNoFileFound_shallCallServiceMethodAndReturnsNull",
    () async {
      when(
        () => logService.exportLogFiles(any()),
      ).thenAnswer((_) => Future.value(null));

      final result = await loggerUtilitySUT.exportLogs(
        type: LogsExportType.all,
      );

      expect(result, isA<String?>());
      expect(result, isNull);

      verify(
        () => logService.exportLogFiles(any()),
      ).called(1);
    },
  );

  test(
    "exportLogs_whenCalledAndFileFound_shallCallServiceMethodAndReturnsPath",
    () async {
      when(
        () => logService.exportLogFiles(any()),
      ).thenAnswer((_) => Future.value("fake-path"));

      final result = await loggerUtilitySUT.exportLogs(
        type: LogsExportType.all,
      );

      expect(result, isA<String?>());
      expect(result, isNotNull);
      expect(result, isNotEmpty);
      expect(result, equals("fake-path"));

      verify(
        () => logService.exportLogFiles(any()),
      ).called(1);
    },
  );

  test(
    "clearLogsFor_whenCalledWithDate_shallCallServiceMethod",
    () async {
      when(
        () => logService.clearLogsBefore(days: any(named: "days")),
      ).thenAnswer((_) => Future.value());

      expectLater(
        loggerUtilitySUT.clearLogsBefore(3),
        completes,
      );

      verify(
        () => logService.clearLogsBefore(days: any(named: "days")),
      ).called(1);
    },
  );

  group("logIntoCustomFile path sanitization test", () {
    setUpAll(() async {
      // Ensures the shared SUT is initialized even if earlier tests change.
      await loggerUtilitySUT.initLogger();
    });

    test(
      "logIntoCustomFile_withBackslashTraversalPath_throwsArgumentError",
      () {
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "..\\outside\\file.log",
            message: "message",
          ),
          throwsArgumentError,
        );
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "a\\..\\b.log",
            message: "message",
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      "logIntoCustomFile_withMidPathTraversalSegment_throwsArgumentError",
      () {
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "a/../b.log",
            message: "message",
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      "logIntoCustomFile_withCurrentDirSegment_throwsArgumentError",
      () {
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "./file.log",
            message: "message",
          ),
          throwsArgumentError,
        );
        expect(
          () => loggerUtilitySUT.logIntoCustomFile(
            filePath: "a/./b.log",
            message: "message",
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      "logIntoCustomFile_withMessyButSafeSeparators_returnsNormally",
      () {
        const safePaths = [
          "a//b.log",
          "logs\\api\\login.log",
          "a/b/c/d.log",
        ];
        for (final path in safePaths) {
          expect(
            () => loggerUtilitySUT.logIntoCustomFile(
              filePath: path,
              message: "message",
            ),
            returnsNormally,
            reason: "expected '$path' to be accepted",
          );
        }
      },
    );
  });

  group("lifecycle test", () {
    test(
      "dispose_calledBeforeInitOrTwice_returnsNormally",
      () {
        final freshUtility = LoggerUtility(logService: logService);

        expect(() => freshUtility.dispose(), returnsNormally);
        // Disposing again shall be idempotent.
        expect(() => freshUtility.dispose(), returnsNormally);
      },
    );

    group("disposed logger test", () {
      late LoggerUtility localLogger;

      setUpAll(() async {
        localLogger = LoggerUtility(logService: logService);
        await localLogger.initLogger(
          logIntoFile: false,
          wantConsoleLog: false,
        );
        localLogger.dispose();
      });

      tearDownAll(() {
        // Cleans up the isolate respawned by the re-initialization test.
        localLogger.dispose();
      });

      test(
        "logMessage_errorTypeAfterDisposeWithFileLoggingDisabled_throwsNotInitializedException",
        () async {
          // Error type bypasses the logIntoFile=false preference and always
          // attempts the file write, which must fail once disposed.
          await expectLater(
            () => localLogger.logMessage(
              type: LogType.error,
              tag: "tag",
              message: "message",
            ),
            throwsA(isA<IsolateLoggerNotInitializedException>()),
          );
        },
      );

      test(
        "logMessage_infoTypeAfterDisposeWithFileLoggingDisabled_completesNormally",
        () async {
          // Info type honors logIntoFile=false, so the disposed state is
          // never touched and the call completes.
          await expectLater(
            localLogger.logMessage(
              type: LogType.info,
              tag: "tag",
              message: "message",
            ),
            completes,
          );
        },
      );

      test(
        "logIntoCustomFile_afterDispose_throwsNotInitializedException",
        () {
          expect(
            () => localLogger.logIntoCustomFile(
              filePath: "a/b.log",
              message: "message",
            ),
            throwsA(isA<IsolateLoggerNotInitializedException>()),
          );
        },
      );

      test(
        "initLogger_afterDispose_reinitializesAndLoggingWorksAgain",
        () async {
          await localLogger.initLogger();

          await expectLater(
            localLogger.logMessage(
              type: LogType.error,
              tag: "tag",
              message: "message",
            ),
            completes,
          );
          expect(
            () => localLogger.logIntoCustomFile(
              filePath: "a/b.log",
              message: "message",
            ),
            returnsNormally,
          );
        },
      );
    });
  });

  test(
    "clearLogsBefore_whenCalledWithDays_passesExactDaysValueToService",
    () async {
      when(
        () => logService.clearLogsBefore(days: any(named: "days")),
      ).thenAnswer((_) => Future.value());

      await loggerUtilitySUT.clearLogsBefore(5);

      verify(
        () => logService.clearLogsBefore(days: 5),
      ).called(1);
    },
  );

  test(
    "exportLogs_whenCalledWithTypeAndPrefix_passesBothThroughToService",
    () async {
      when(
        () => logService.exportLogFiles(
          any(),
          logZipFilePrefix: any(named: "logZipFilePrefix"),
        ),
      ).thenAnswer((_) => Future.value("zip-path"));

      final result = await loggerUtilitySUT.exportLogs(
        type: LogsExportType.today,
        logZipFilePrefix: "my_prefix",
      );

      expect(result, equals("zip-path"));
      verify(
        () => logService.exportLogFiles(
          LogsExportType.today,
          logZipFilePrefix: "my_prefix",
        ),
      ).called(1);
    },
  );
}
