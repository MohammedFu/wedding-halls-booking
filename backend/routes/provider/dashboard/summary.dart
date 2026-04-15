import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    get: () async {
      final user = await context.userFromJWT;
      final summary = await (await context.injectProviderRepository())
          .getDashboardSummary(user!.email);
      if (summary == null) {
        return notFound('Provider profile not found');
      }
      return Response.json(body: summary.toJson());
    },
    orElse: () => methodNotAllowed('GET'),
  );
}
