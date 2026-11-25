import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class DioLogInterceptor extends Interceptor {
  DioLogInterceptor(this.logger);

  static const _tag = 'DioLogInterceptor';
  static const _startedAtKey = 'posewear.logging.requestStartedAt';
  static final _sensitivePathSegment = RegExp(
    r'(^|[-_])(api[-_]?key|access[-_]?token|secret|password|authorization|bearer|token|credential|key)([-_]|$)',
    caseSensitive: false,
  );
  static final _opaquePathSegment = RegExp(r'^[A-Za-z0-9_-]{32,}$');

  final Logger logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAtKey] = DateTime.now();
    logger.i(
      () =>
          '[$_tag] *** Request *** ${options.method} ${_safeUri(options.uri)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    final status = response.statusCode;
    String message() =>
        '[$_tag] *** Response *** ${options.method} '
        '${_safeUri(options.uri)} status=${status ?? 'unknown'} '
        'duration=${_elapsedMs(options)}ms';
    if (status != null && status >= 500) {
      logger.e(message);
    } else if (status != null && status >= 400) {
      logger.w(message);
    } else {
      logger.i(message);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final status = err.response?.statusCode;
    String message() =>
        '[$_tag] *** DioException *** ${options.method} '
        '${_safeUri(options.uri)} status=${status ?? 'none'} '
        'type=${err.type.name} duration=${_elapsedMs(options)}ms';

    if (err.type == DioExceptionType.cancel) {
      logger.d(message);
    } else if ((status != null && status >= 500) ||
        err.type == DioExceptionType.badCertificate ||
        err.type == DioExceptionType.unknown) {
      logger.e(message);
    } else {
      logger.w(message);
    }
    handler.next(err);
  }

  static int _elapsedMs(RequestOptions options) {
    final startedAt = options.extra.remove(_startedAtKey);
    if (startedAt is! DateTime) return 0;
    return DateTime.now().difference(startedAt).inMilliseconds;
  }

  static String _safeUri(Uri uri) {
    final host = uri.host.isEmpty ? '<host>' : uri.host;
    final port = uri.hasPort ? ':${uri.port}' : '';
    final path = _safePath(uri.pathSegments);
    final query = uri.hasQuery ? '?<redacted>' : '';
    return '${uri.scheme}://$host$port/${path.isEmpty ? '' : path}$query';
  }

  static String _safePath(List<String> segments) {
    final safeSegments = <String>[];
    var redactNextSegment = false;
    for (final segment in segments) {
      if (_sensitivePathSegment.hasMatch(segment)) {
        safeSegments.add('<redacted>');
        redactNextSegment = true;
      } else if (redactNextSegment) {
        safeSegments.add('<redacted>');
        redactNextSegment = false;
      } else {
        safeSegments.add(_safePathSegment(segment));
      }
    }
    return safeSegments.join('/');
  }

  static String _safePathSegment(String segment) {
    final normalized = segment.toLowerCase();
    if (_opaquePathSegment.hasMatch(segment) ||
        normalized.startsWith('sk-') ||
        normalized.startsWith('aiza')) {
      return '<redacted>';
    }
    return Uri.encodeComponent(segment);
  }
}
