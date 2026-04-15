import 'package:core/models/marketplace/catalog_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    get: () async {
      final user = await context.userFromJWT;
      final response = await (await context.injectProviderRepository())
          .listServices(user!.email);
      return Response.json(body: response.toJson());
    },
    post: () async {
      final user = await context.userFromJWT;
      final request = ProviderServiceUpsertRequest.fromJson(
        await context.request.bodyAsMap,
      );
      final service =
          await (await context.injectProviderRepository()).createService(
        userEmail: user!.email,
        request: request,
      );
      if (service == null) {
        return badRequest(
          'Provider profile not found or service could not be created',
        );
      }
      return Response.json(body: service.toJson());
    },
    orElse: () => methodNotAllowed('GET or POST'),
  );
}
