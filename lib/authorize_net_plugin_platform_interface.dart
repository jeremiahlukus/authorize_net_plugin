import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'authorize_net_plugin_pigeon.dart';

/// The interface a platform implementation of authorize_net_plugin provides.
abstract class AuthorizeNetPluginPlatform extends PlatformInterface {
  /// Constructs a AuthorizeNetPluginPlatform.
  AuthorizeNetPluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static AuthorizeNetPluginPlatform _instance = PigeonAuthorizeNetPlugin();

  /// The instance of [AuthorizeNetPluginPlatform] to use.
  ///
  /// Defaults to [PigeonAuthorizeNetPlugin].
  static AuthorizeNetPluginPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [AuthorizeNetPluginPlatform] when
  /// they register themselves.
  static set instance(AuthorizeNetPluginPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Requests a payment nonce for the given card.
  ///
  /// The optional fields are `null` when the caller left them out or blank.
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
    throw UnimplementedError('authorizeNetToken() has not been implemented.');
  }
}
