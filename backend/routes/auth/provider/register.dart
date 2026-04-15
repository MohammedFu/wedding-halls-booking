import 'package:core/models/marketplace/catalog_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    post: () async {
      final user = await context.userFromJWT;
      final request = ProviderRegistrationRequest.fromJson(
        await context.request.bodyAsMap,
      );
      final provider = await (await context.injectProviderRepository())
          .registerProvider(user: user!, request: request);
      return Response.json(body: provider.toJson());
    },
    orElse: () => methodNotAllowed('POST'),
  );
}
