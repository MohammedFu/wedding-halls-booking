import 'package:core/models/marketplace/catalog_models.dart';
import 'package:dart_frog/dart_frog.dart';

import '../../src/utils/api_utils.dart';
import '../../src/utils/extensions.dart';

Future<Response> onRequest(RequestContext context) async {
  return await context.onRequestMethod(
    patch: () async {
      final user = await context.userFromJWT;
      final body = await context.request.bodyAsMap;
      final serviceId = body['serviceId'] as String?;
      final rulesRaw = body['pricingRule'] as Map<String, dynamic>?;
      if (serviceId == null || rulesRaw == null) {
        return badRequest('serviceId and pricingRule are required');
      }
      final success =
          await (await context.injectProviderRepository()).updatePricingRules(
        userEmail: user!.email,
        serviceId: serviceId,
        pricingRule: PricingRule.fromJson(rulesRaw),
      );
      return Response.json(body: {'success': success});
    },
    orElse: () => methodNotAllowed('PATCH'),
  );
}
