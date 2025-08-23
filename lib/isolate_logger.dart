/// A lightweight and efficient logging library for Flutter apps that runs on an **isolate** to ensure non-blocking, reliable log handling.
///
/// The `isolate_logger` library provides developers with tools to:
/// - Offload log writing and processing to a separate isolate.
/// - Configure log formatting, file extension, and export types.
/// - Capture initialization and runtime exceptions gracefully.
/// - Enhance app performance by preventing main-thread blocking during logging.
///
/// # Features
/// - Multiple log time formats for flexibility.
/// - Support for various export types (console, file, or both).
/// - Customizable log file extensions.
/// - Exception handling tailored for logger initialization and runtime issues.
///
/// # Exported Modules
/// - [LogTimeFormat] – Enum for log timestamp formats.
/// - [LogsExportType] – Enum for log export destinations.
/// - [LogFileExtension] – Enum for supported file extensions.
/// - [WebNotSupportedException] and [IsolateLoggerNotInitializedException] – Error handling for logger lifecycle.
/// - [IsolateLogger] – Main class to manage logging in a separate isolate.
///
///
/// {@category IsolateLogger}
library isolate_logger;

export 'src/enum/log_time_format.dart';
export 'src/enum/logs_export_type.dart';
export 'src/enum/log_file_extension.dart';
export 'src/exception/exceptions.dart';
export 'src/isolate_logger.dart';
