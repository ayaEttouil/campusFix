import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import 'auth_interceptor.dart';
import 'session_events.dart';
import 'token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: Env.connectTimeout,
      receiveTimeout: Env.receiveTimeout,
      sendTimeout: Env.sendTimeout,
      responseType: ResponseType.json,
      headers: const <String, dynamic>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  final sessionEvents = ref.watch(sessionEventsProvider);

  dio.interceptors.add(
    AuthInterceptor(
      ref.watch(tokenStorageProvider),
      onSessionExpiree: () async {
        sessionEvents.signalerSessionExpiree();
      },
    ),
  );

  ref.onDispose(() => dio.close(force: true));

  return dio;
});
