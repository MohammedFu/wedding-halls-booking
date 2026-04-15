import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return await context.onRequestMethod(
    get: () async {
      final rawDate = context.request.uri.queryParameters['date'];
      if (rawDate == null) {
        return badRequest('Query parameter "date" is required');
      }
      final date = DateTime.tryParse(rawDate);
      if (date == null) {
        return badRequest('Invalid date format');
      }
      final slots =
          await (await context.injectBookingRepository()).getAvailability(
        serviceId: id,
        date: date,
      );
      return Response.json(
        body: {
          'serviceId': id,
          'items': slots.map((slot) => slot.toJson()).toList(),
        },
      );
    },
    orElse: () => methodNotAllowed('GET'),
  );
}
