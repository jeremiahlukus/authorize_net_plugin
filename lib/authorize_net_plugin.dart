import 'authorize_net_plugin_platform_interface.dart';

/// Wraps the Authorize.Net Accept SDKs for Android and iOS.
class AuthorizeNetPlugin {
  /// Requests a payment nonce (the opaque data value) for the given card.
  ///
  /// [env] is `production` for the live environment and anything else for the
  /// sandbox. [cardNumber], [expirationMonth] (`MM`) and [expirationYear]
  /// (`YY` or `YYYY`) are required by both SDKs, as are the merchant's
  /// [apiLoginId] and public client key, [clientId].
  ///
  /// [cardCvv], [zipCode] and [cardHolderName] are optional. The SDKs validate
  /// any value they are given, so a value that is `null`, empty or only
  /// whitespace is left out of the request instead of being sent as a blank.
  ///
  /// Throws a `PlatformException` when the SDK rejects the request. Its `code`
  /// is the Authorize.Net message code and its `message` the message text.
  static Future<String> authorizeNetToken({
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
    return AuthorizeNetPluginPlatform.instance.authorizeNetToken(
      env: env,
      cardNumber: cardNumber,
      expirationMonth: expirationMonth,
      expirationYear: expirationYear,
      apiLoginId: apiLoginId,
      clientId: clientId,
      cardCvv: _absentIfBlank(cardCvv),
      zipCode: _absentIfBlank(zipCode),
      cardHolderName: _absentIfBlank(cardHolderName),
    );
  }

  static String? _absentIfBlank(String? value) {
    return value == null || value.trim().isEmpty ? null : value;
  }
}
