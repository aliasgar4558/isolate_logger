/// Represents the possible file extensions for log files.
///
/// - [log]: Represents a `.log` file extension, typically used for plain text log files.
/// - [text]: Represents a `.txt` file extension, generally used for human-readable text files.
enum LogFileExtension {
  /// Represents a `.log` file extension.
  log,

  /// Represents a `.text` file extension.
  text;

  String get value => switch (this) {
        LogFileExtension.log => 'log',
        LogFileExtension.text => 'txt',
      };
}
