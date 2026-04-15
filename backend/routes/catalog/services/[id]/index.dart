import 'package:dart_frog/dart_frog.dart';

import '../../../../src/utils/api_utils.dart';
import '../../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return await context.onRequestMethod(
    get: () async {
      final service =
          await (await context.injectCatalogRepository()).getService(id);
      if (service == null) {
        return notFound('Service not found');
      }
      return Response.json(body: service.toJson());
    },
    orElse: () => methodNotAllowed('GET'),
  );
}
