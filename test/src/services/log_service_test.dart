import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:isolate_logger/isolate_logger.dart';
import 'package:isolate_logger/src/helper/constants.dart';
import 'package:isolate_logger/src/services/log_service.dart';
import 'package:isolate_logger/src/services/log_service_impl.dart';
import 'package:path/path.dart' as path;

import '../../app_mocks.dart';

void main() {
  late ILogService logServiceSUT;

  setUpAll(() async {
    PathProviderPlatform.instance = FakePathProvider();
    logServiceSUT = LogServiceImpl();
    await logServiceSUT.clearAllLogs();
  });

  test(
    "appLogsDirectory_whenCalled_returnsLogsDirectoryPath",
    () async {
      final logsDirectory = await logServiceSUT.appLogsDirectory;
      expect(logsDirectory, isA<Directory>());
      expect(logsDirectory, isNotNull);
      expect(
        logsDirectory.path,
        equals(path.join("app-support-dir", kLogFilesFolderName)),
      );
    },
  );

  test(
    "appLogsZipDirectory_whenCalled_returnsLogsZipDirectoryPath",
    () async {
      final logsDirectory = await logServiceSUT.appLogsZipDirectory;
      expect(logsDirectory, isA<Directory>());
      expect(logsDirectory, isNotNull);
      expect(
        logsDirectory.path,
        equals(path.join("temp-dir", kLogFilesFolderName)),
      );
    },
  );

  test(
    "exportLogFiles_whenDirNotExist_returnsNull",
    () async {
      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.all,
      );
      expect(zipFilePath, isA<String?>());
      expect(zipFilePath, isNull);
    },
  );

  test(
    "exportLogFiles_whenDirExistsButNoLogAdded_returnsNull",
    () async {
      final logsDirectory = await logServiceSUT.appLogsDirectory;
      await logsDirectory.create(recursive: true);
      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.all,
      );
      expect(zipFilePath, isA<String?>());
      expect(zipFilePath, isNull);
    },
  );

  test('log_whenNoFileExists_itCreatesNewFileAndWriteContentInIt', () async {
    final fileName = 'test_log.txt';
    final message = 'Hello World';

    logServiceSUT.log(fileName: fileName, message: message);
    await Future.delayed(const Duration(milliseconds: 300));

    final logDir = await logServiceSUT.appLogsDirectory;
    final file = File(path.join(logDir.path, fileName));

    // Verify file exists
    expect(file.existsSync(), isTrue);

    // Verify content
    final content = file.readAsStringSync();
    expect(content.trim(), message);
  });

  test(
    "exportLogFilesForTodayData_whenDirExistsWithData_shallReturnZipFilePath",
    () async {
      final logsDirectory = await logServiceSUT.appLogsDirectory;
      await logsDirectory.create(recursive: true);
      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.today,
      );
      expect(zipFilePath, isA<String?>());
      expect(zipFilePath, isNotNull);
      expect(zipFilePath, isNotEmpty);
      expect(
        zipFilePath,
        equals(
          "temp-dir/AppLogs/${DateFormat(kZipFileNameDateFormat).format(DateTime.now())}.zip",
        ),
      );
    },
  );

  test(
    "exportLogFilesForAllData_whenDirExistsWithData_shallReturnZipFilePath",
    () async {
      final logsDirectory = await logServiceSUT.appLogsDirectory;
      await logsDirectory.create(recursive: true);
      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.all,
      );
      expect(zipFilePath, isA<String?>());
      expect(zipFilePath, isNotNull);
      expect(zipFilePath, isNotEmpty);
      expect(
        zipFilePath,
        equals(
          "temp-dir/AppLogs/${DateFormat(kZipFileNameDateFormat).format(DateTime.now())}.zip",
        ),
      );
    },
  );

  test(
    "exportLogFilesForAllData_whenDirExistsAndConsumerProvidedPrefix_shallReturnZipFilePathWithPrefix",
    () async {
      const String kZipFileNamePrefix = "testPrefix";
      final logsDirectory = await logServiceSUT.appLogsDirectory;
      await logsDirectory.create(recursive: true);
      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.all,
        logZipFilePrefix: kZipFileNamePrefix,
      );
      expect(zipFilePath, isA<String?>());
      expect(zipFilePath, isNotNull);
      expect(zipFilePath, isNotEmpty);
      expect(
        zipFilePath,
        equals(
          "temp-dir/AppLogs/${kZipFileNamePrefix}_${DateFormat(kZipFileNameDateFormat).format(DateTime.now())}.zip",
        ),
      );
    },
  );

  test(
    "exportLogFiles_whenLogsExistInSubDirectories_shallExportWithoutError",
    () async {
      // custom file logging creates files inside sub-directories; export
      // must skip directory entities and include the nested files.
      logServiceSUT.log(
        fileName: "service_info/login_api_123.log",
        message: "custom file log entry",
      );
      await Future.delayed(const Duration(milliseconds: 300));

      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.all,
      );
      expect(zipFilePath, isNotNull);
      expect(zipFilePath, isNotEmpty);
    },
  );

  test(
    "clearAllLogs_whenCalled_shallRemoveAllLogFilesAndStoredZipFilesAsWell",
    () async {
      await logServiceSUT.clearAllLogs();

      final logsDirectory = await logServiceSUT.appLogsDirectory;
      await logsDirectory.create(recursive: true);
      final zipFilePath = await logServiceSUT.exportLogFiles(
        LogsExportType.all,
      );
      expect(zipFilePath, isA<String?>());
      expect(zipFilePath, isNull);
    },
  );

  group("clearLogsFor tests", () {
    test(
      "clearLogsFor_whenDirNotExist_completes",
      () async {
        expectLater(
          logServiceSUT.clearLogsBefore(days: 2),
          completes,
        );
      },
    );

    test(
      "exportLogFilesForTodayData_whenDirExistsWithDataForClearingLogsFor_shallReturnZipFilePath",
      () async {
        logServiceSUT.log(
          fileName: "test.txt",
          message: "This is the test message",
        );
        await Future.delayed(const Duration(milliseconds: 300));

        final logsDirectory = await logServiceSUT.appLogsDirectory;
        await logsDirectory.create(recursive: true);
        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.today,
        );
        expect(zipFilePath, isA<String?>());
        expect(zipFilePath, isNotNull);
        expect(zipFilePath, isNotEmpty);
        expect(
          zipFilePath,
          equals(
            "temp-dir/AppLogs/${DateFormat(kZipFileNameDateFormat).format(DateTime.now())}.zip",
          ),
        );
      },
    );

    test(
      "clearLogsFor_whenDirExist_shallClearTheFiles",
      () async {
        await logServiceSUT.clearLogsBefore(days: 0);
        final logsDirectory = await logServiceSUT.appLogsDirectory;
        await logsDirectory.create(recursive: true);
        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.all,
        );
        expect(zipFilePath, isA<String?>());
        expect(zipFilePath, isNull);
      },
    );
  });

  group("behavioral coverage tests", () {
    // Every test in this group starts from a clean slate and cleans up
    // afterwards, so it stays independent of the ordered tests above.
    setUp(() async {
      await logServiceSUT.clearAllLogs();
    });

    tearDown(() async {
      await logServiceSUT.clearAllLogs();
    });

    test(
      "exportLogFiles_whenAllTypeWithNestedLogs_zipContainsRelativeEntriesWithContent",
      () async {
        logServiceSUT.log(
          fileName: "root_a.log",
          message: "root entry",
        );
        logServiceSUT.log(
          fileName: "service_info/nested_b.log",
          message: "nested entry",
        );
        await Future.delayed(const Duration(milliseconds: 300));

        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.all,
        );

        expect(zipFilePath, isNotNull);
        final archive = ZipDecoder().decodeBytes(
          File(zipFilePath!).readAsBytesSync(),
        );
        expect(
          archive.files.map((file) => file.name).toSet(),
          equals({"root_a.log", "service_info/nested_b.log"}),
        );
        expect(
          utf8.decode(archive.findFile("root_a.log")!.content),
          equals("root entry\n"),
        );
        expect(
          utf8.decode(archive.findFile("service_info/nested_b.log")!.content),
          equals("nested entry\n"),
        );
      },
    );

    test(
      "exportLogFiles_whenTodayTypeAndFileModifiedYesterday_excludesOldFileFromZip",
      () async {
        logServiceSUT.log(
          fileName: "today_file.log",
          message: "fresh entry",
        );
        logServiceSUT.log(
          fileName: "old_file.log",
          message: "stale entry",
        );
        await Future.delayed(const Duration(milliseconds: 300));
        final logsDirectory = await logServiceSUT.appLogsDirectory;
        File(path.join(logsDirectory.path, "old_file.log")).setLastModifiedSync(
          DateTime.now().subtract(const Duration(days: 1)),
        );

        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.today,
        );

        expect(zipFilePath, isNotNull);
        final archive = ZipDecoder().decodeBytes(
          File(zipFilePath!).readAsBytesSync(),
        );
        final archivedFileNames = archive.files.map((file) => file.name).toList();
        expect(archivedFileNames, contains("today_file.log"));
        expect(archivedFileNames, isNot(contains("old_file.log")));
      },
    );

    test(
      "exportLogFiles_whenTodayTypeAndAllFilesAreOld_returnsNull",
      () async {
        logServiceSUT.log(
          fileName: "stale.log",
          message: "stale entry",
        );
        await Future.delayed(const Duration(milliseconds: 300));
        final logsDirectory = await logServiceSUT.appLogsDirectory;
        File(path.join(logsDirectory.path, "stale.log")).setLastModifiedSync(
          DateTime.now().subtract(const Duration(days: 2)),
        );

        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.today,
        );

        expect(zipFilePath, isNull);
        // no zip file shall be created either - the zip directory is only
        // created when an encoded archive gets written into it.
        final logsZipDirectory = await logServiceSUT.appLogsZipDirectory;
        expect(logsZipDirectory.existsSync(), isFalse);
      },
    );

    test(
      "exportLogFiles_whenLogsDirContainsOnlyEmptySubDirectory_returnsNull",
      () async {
        final logsDirectory = await logServiceSUT.appLogsDirectory;
        Directory(path.join(logsDirectory.path, "empty_sub")).createSync(
          recursive: true,
        );

        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.all,
        );

        expect(zipFilePath, isNull);
      },
    );

    test(
      "log_whenCalledMultipleTimes_appendsMessagesInOrderWithTrailingNewlines",
      () async {
        const fileName = "append_order.log";

        logServiceSUT.log(fileName: fileName, message: "first");
        logServiceSUT.log(fileName: fileName, message: "second");
        logServiceSUT.log(fileName: fileName, message: "third");
        await Future.delayed(const Duration(milliseconds: 300));

        final logsDirectory = await logServiceSUT.appLogsDirectory;
        final content = File(path.join(logsDirectory.path, fileName)).readAsStringSync();
        expect(content, equals("first\nsecond\nthird\n"));
      },
    );

    test(
      "clearLogsBefore_whenFilesOlderThanGivenDays_removesOldKeepsRecentAndDeletesZipDir",
      () async {
        logServiceSUT.log(fileName: "recent.log", message: "recent msg");
        logServiceSUT.log(fileName: "old.log", message: "old msg");
        logServiceSUT.log(
          fileName: "sub/old_nested.log",
          message: "old nested msg",
        );
        await Future.delayed(const Duration(milliseconds: 300));

        // export once so that the zip directory exists beforehand.
        final zipFilePath = await logServiceSUT.exportLogFiles(
          LogsExportType.all,
        );
        expect(zipFilePath, isNotNull);
        final logsZipDirectory = await logServiceSUT.appLogsZipDirectory;
        expect(logsZipDirectory.existsSync(), isTrue);

        final logsDirectory = await logServiceSUT.appLogsDirectory;
        final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));
        File(path.join(logsDirectory.path, "old.log")).setLastModifiedSync(threeDaysAgo);
        File(path.join(logsDirectory.path, "sub", "old_nested.log"))
            .setLastModifiedSync(threeDaysAgo);

        await logServiceSUT.clearLogsBefore(days: 2);

        expect(
          File(path.join(logsDirectory.path, "old.log")).existsSync(),
          isFalse,
        );
        expect(
          File(path.join(logsDirectory.path, "sub", "old_nested.log")).existsSync(),
          isFalse,
        );
        final recentFile = File(path.join(logsDirectory.path, "recent.log"));
        expect(recentFile.existsSync(), isTrue);
        expect(recentFile.readAsStringSync(), equals("recent msg\n"));
        expect(logsZipDirectory.existsSync(), isFalse);
      },
    );
  });

  tearDownAll(() async {
    await logServiceSUT.clearAllLogs();
  });
}
