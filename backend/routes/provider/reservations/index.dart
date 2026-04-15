import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    get: () async {
      final user = await context.userFromJWT;
      final response = await (await context.injectProviderRepository())
          .listReservations(user!.email);
      return Response.json(body: response.toJson());
    },
    orElse: () => methodNotAllowed('GET'),
  );
}
