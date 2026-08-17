import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:latache/Utils/constants.dart';
import 'package:dio/dio.dart';
import 'dio_connectivity_request_retrier.dart';

class AppInterceptors extends Interceptor {
  final DioConnectivityRequestRetrier requestRetrier;

  AppInterceptors({
    required this.requestRetrier,
  });

  @override
  Future onError(DioError err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err)) {
      try {
        log("try...........");
        return requestRetrier.scheduleRequestRetry(err.requestOptions);
      } catch (e) {
        log("cat...........");

        /// Let any new error from the retrier pass through
        ///
        return e;
      }
    } else if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioErrorType.sendTimeout ||
        err.type == DioErrorType.receiveTimeout) {
      throw TimeoutException(NO_DATA_RESPONSE);
    }
    /// Let the error pass through if it's not the error we're looking for
    return err;
  }

  bool _shouldRetry(DioError err) {
    return err.type == DioExceptionType.connectionTimeout &&
        err.error != null &&
        err.error is SocketException;
  }
}
