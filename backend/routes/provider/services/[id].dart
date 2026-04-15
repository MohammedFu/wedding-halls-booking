import 'package:core/models/marketplace/catalog_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../../src/utils/api_utils.dart';
import '../../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return await context.onRequestMethod(
    patch: () async {
      final user = await context.userFromJWT;
      final request = ProviderServiceUpsertRequest.fromJson(
        await context.request.bodyAsMap,
      );
      final service =
          await (await context.injectProviderRepository()).updateService(
        userEmail: user!.email,
        serviceId: id,
        request: request,
      );
      if (service == null) {
        return notFound('Service not found for this provider');
      }
      return Response.json(body: service.toJson());
    },
    delete: () async {
      final user = await context.userFromJWT;
      final success =
          await (await context.injectProviderRepository()).deactivateService(
        userEmail: user!.email,
        serviceId: id,
      );
      if (!success) {
        return notFound('Service not found for this provider');
      }
      return Response.json(body: {'success': true});
    },
    orElse: () => methodNotAllowed('PATCH or DELETE'),
  );
}
