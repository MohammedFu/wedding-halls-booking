import 'package:core/models/marketplace/booking_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../src/utils/api_utils.dart';
import '../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return methodNotAllowed('POST');
  }

  final user = await context.userFromJWT;
  final request =
      DepositIntentRequest.fromJson(await context.request.bodyAsMap);
  final response =
      await (await context.injectBookingRepository()).createDepositIntent(
    eventOrderId: request.eventOrderId,
    userEmail: user!.email,
  );
  if (response == null) {
    return notFound('Order not found');
  }

  return Response.json(body: response.toJson());
}
