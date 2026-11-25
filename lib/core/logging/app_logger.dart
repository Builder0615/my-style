import 'dart:io';

import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';

abstract final class AppLogger {
  static Logger? _logger;

  static Logger get instance =>
      _logger ?? (throw StateError('AppLogger.initialize must run first.'));

  static Future<void> initialize() async {
    final consoleLogger = _createLogger(ConsoleOutput());
    await consoleLogger.init;
    _logger = consoleLogger;

    Logger? fileLogger;
    try {
      final supportDirectory = await getApplicationSupportDirectory();
      final logDirectory = Directory('${supportDirectory.path}/logs');
      await logDirectory.create(recursive: true);

      fileLogger = _createLogger(
        MultiOutput([
          ConsoleOutput(),
          AdvancedFileOutput(
            path: logDirectory.path,
            latestFileName: 'posewear.log',
            maxFileSizeKB: 1024,
            maxRotatedFilesCount: 5,
          ),
        ]),
      );
      await fileLogger.init;
      _logger = fileLogger;
      await consoleLogger.close();
      fileLogger.i(
        () => '[AppLogger] Logging initialized with console and local file output.',
      );
    } catch (error) {
      if (fileLogger != null) {
        await fileLogger.close();
      }
      consoleLogger.w(
        () =>
            '[AppLogger] Local file output is unavailable (${error.runtimeType}); console logging remains active.',
      );
    }
  }

  static Logger _createLogger(LogOutput output) => Logger(
    filter: ProductionFilter(),
    level: Level.trace,
    printer: SimplePrinter(printTime: true, colors: false),
    output: output,
  );
}
