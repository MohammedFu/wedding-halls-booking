import 'package:dart_frog/dart_frog.dart';

import '../../../../src/utils/api_utils.dart';
import '../../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return await context.onRequestMethod(
    post: () async {
      final user = await context.userFromJWT;
      final success =
          await (await context.injectProviderRepository()).approveReservation(
        userEmail: user!.email,
        reservationId: id,
      );
      if (!success) {
        return notFound('Reservation not found or cannot be approved');
      }
      return Response.json(body: {'success': true});
    },
    orElse: () => methodNotAllowed('POST'),
  );
}
