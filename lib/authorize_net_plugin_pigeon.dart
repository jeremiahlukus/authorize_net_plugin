import 'package:flutter/foundation.dart';

import 'authorize_net_plugin_platform_interface.dart';
import 'src/messages.g.dart';

/// An implementation of [AuthorizeNetPluginPlatform] that uses Pigeon.
class PigeonAuthorizeNetPlugin extends AuthorizeNetPluginPlatform {
  /// Creates a new plugin implementation instance.
  PigeonAuthorizeNetPlugin({@visibleForTesting AuthorizeNetPluginApi? api})
    : _hostApi = api ?? AuthorizeNetPluginApi();

  final AuthorizeNetPluginApi _hostApi;

  @override
  Future<String> authorizeNetToken({
    required String env,
    required String cardNumber,
    required String expirationMonth,
    required String expirationYear,
    required String apiLoginId,
    required String clientId,
    String? cardCvv,
    String? zipCode,
    String? cardHolderName,
  }) {
    return _hostApi.authorizeNetToken(
      TokenRequest(
        env: env,
        cardNumber: cardNumber,
        expirationMonth: expirationMonth,
        expirationYear: expirationYear,
        apiLoginId: apiLoginId,
        clientId: clientId,
        cardCvv: cardCvv,
        zipCode: zipCode,
        cardHolderName: cardHolderName,
      ),
    );
  }
}
