import 'dart:io';

import 'package:dart_frog/dart_frog.dart';

Response methodNotAllowed(String method) => Response(
      statusCode: HttpStatus.badRequest,
      body: 'This endpoint only supports $method requests!',
    );

Response badRequest(String message) => Response(
      statusCode: HttpStatus.badRequest,
      body: message,
    );

Response notFound(String message) => Response(
      statusCode: HttpStatus.notFound,
      body: message,
    );

T? enumFromName<T extends Enum>(Iterable<T> values, String? raw) {
  if (raw == null || raw.isEmpty) return null;
  for (final value in values) {
    if (value.name.toLowerCase() == raw.toLowerCase()) return value;
  }
  return null;
}
