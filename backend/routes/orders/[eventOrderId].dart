import 'package:dart_frog/dart_frog.dart';

import '../../src/utils/api_utils.dart';
import '../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context, String eventOrderId) async {
  return await context.onRequestMethod(
    get: () async {
      final user = await context.userFromJWT;
      final order =
          await (await context.injectBookingRepository()).getOrderDetails(
        eventOrderId: eventOrderId,
        userEmail: user!.email,
      );
      if (order == null) {
        return notFound('Order not found');
      }
      return Response.json(body: order.toJson());
    },
    orElse: () => methodNotAllowed('GET'),
  );
}
