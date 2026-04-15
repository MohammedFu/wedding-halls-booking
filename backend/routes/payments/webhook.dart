import 'package:core/models/marketplace/booking_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../src/utils/api_utils.dart';
import '../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return methodNotAllowed('POST');
  }

  final request =
      PaymentWebhookRequest.fromJson(await context.request.bodyAsMap);
  final response =
      await (await context.injectBookingRepository()).processPaymentWebhook(
    request,
  );

  return Response.json(body: response.toJson());
}
