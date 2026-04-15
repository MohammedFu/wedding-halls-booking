import 'package:core/models/marketplace/enums.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    get: () async {
      final uri = context.request.uri;
      final category = enumFromName(
        ServiceCategory.values,
        uri.queryParameters['category'],
      );
      final instantRaw = uri.queryParameters['instantBookable'];
      final response =
          await (await context.injectCatalogRepository()).listServices(
        category: category,
        city: uri.queryParameters['city'],
        instantBookable: instantRaw == null ? null : instantRaw == 'true',
      );
      return Response.json(body: response.toJson());
    },
    orElse: () => methodNotAllowed('GET'),
  );
}
