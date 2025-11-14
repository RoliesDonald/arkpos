import 'dart:developer' as developer;

/// Simple logging utility for the ARKPOS Flutter app
/// Replaces direct print statements with proper logging
class Logger {
  static Logger? _instance;
  static Logger get instance {
    _instance ??= Logger._();
    return _instance!;
  }

  Logger._();

  /// Log debug information
  void debug(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.debug)) {
      _log(LogLevel.debug, message, tag: tag, error: error, stackTrace: stackTrace);
    }
  }

  /// Log information
  void info(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.info)) {
      _log(LogLevel.info, message, tag: tag, error: error, stackTrace: stackTrace);
    }
  }

  /// Log warnings
  void warning(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.warning)) {
      _log(LogLevel.warning, message, tag: tag, error: error, stackTrace: stackTrace);
    }
  }

  /// Log errors
  void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.error)) {
      _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
    }
  }

  /// Log fatal errors
  void fatal(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.fatal)) {
      _log(LogLevel.fatal, message, tag: tag, error: error, stackTrace: stackTrace);
    }
  }

  /// Internal logging method
  void _log(LogLevel level, String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    final timestamp = DateTime.now().toIso8601String();
    final logLevel = level.name.toUpperCase();
    final tagStr = tag != null ? '[$tag] ' : '';

    final logMessage = '[$timestamp] $logLevel $tagStr$message';

    // Use developer.log for proper logging
    developer.log(
      '$tagStr$message',
      time: DateTime.now(),
      level: level.value,
      name: 'ARKPOS',
      error: error,
      stackTrace: stackTrace,
    );

    // Also print for console visibility (remove in production)
    if (level == LogLevel.error || level == LogLevel.fatal) {
      print('🚨 $logMessage');
      if (error != null) print('Error: $error');
      if (stackTrace != null) print('StackTrace: $stackTrace');
    } else if (level == LogLevel.warning) {
      print('⚠️ $logMessage');
    } else {
      print('ℹ️ $logMessage');
    }
  }

  /// Check if we should log at the specified level
  bool _shouldLog(LogLevel level) {
    // In debug mode, log everything
    if (_isDebugMode()) return true;

    // In release mode, only log warnings and errors
    return level.value >= LogLevel.warning.value;
  }

  /// Check if we're in debug mode
  bool _isDebugMode() {
    bool inDebugMode = false;
    assert(inDebugMode = true);
    return inDebugMode;
  }
}

/// Log levels
enum LogLevel {
  debug(0),
  info(1),
  warning(2),
  error(3),
  fatal(4);

  const LogLevel(this.value);
  final int value;
}

/// Extension methods for easy logging
extension LoggerExtension on Object {
  void logDebug(String message, {String? tag}) {
    Logger.instance.debug('$runtimeType: $message', tag: tag);
  }

  void logInfo(String message, {String? tag}) {
    Logger.instance.info('$runtimeType: $message', tag: tag);
  }

  void logWarning(String message, {String? tag}) {
    Logger.instance.warning('$runtimeType: $message', tag: tag);
  }

  void logError(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    Logger.instance.error('$runtimeType: $message', tag: tag, error: error, stackTrace: stackTrace);
  }
}