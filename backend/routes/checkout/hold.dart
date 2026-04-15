import 'package:core/models/marketplace/booking_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../src/utils/api_utils.dart';
import '../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    post: () async {
      final user = await context.userFromJWT;
      final request = HoldRequest.fromJson(await context.request.bodyAsMap);
      final hold = await (await context.injectBookingRepository()).createHold(
        userEmail: user!.email,
        request: request,
      );
      return Response.json(body: hold.toJson());
    },
    orElse: () => methodNotAllowed('POST'),
  );
}
