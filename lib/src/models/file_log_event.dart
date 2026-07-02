/// Payload sent from the main isolate to the logging isolate for every
/// file log entry.
///
/// - [customFilePath]: Relative path (inside the app logs folder) the message
///   shall be written into. When `null`, the default dated log file is used.
/// - [message]: The log content to append into the file.
typedef FileLogEvent = ({String? customFilePath, String message});
