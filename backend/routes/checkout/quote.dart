import 'package:dart_frog/dart_frog.dart';

import '../../src/utils/api_utils.dart';
import '../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    post: () async {
      final user = await context.userFromJWT;
      final body = await context.request.bodyAsMap;
      final eventOrderId = body['eventOrderId'] as String?;
      if (eventOrderId == null || eventOrderId.isEmpty) {
        return badRequest('eventOrderId is required');
      }
      final quote = await (await context.injectBookingRepository()).getQuote(
        eventOrderId: eventOrderId,
        userEmail: user!.email,
      );
      if (quote == null) {
        return notFound('Order not found');
      }
      return Response.json(body: quote.toJson());
    },
    orElse: () => methodNotAllowed('POST'),
  );
}
