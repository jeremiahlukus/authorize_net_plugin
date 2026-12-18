import 'package:pigeon/pigeon.dart';

// The interface between Dart and the host platforms. After editing this file,
// run
//   dart run pigeon --input pigeon/messages.dart
// to regenerate the output files. Never edit the generated files by hand.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'authorize_net_plugin',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/jparrack/authorize_net_plugin/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.jparrack.authorize_net_plugin'),
    swiftOut: [
      'ios/authorize_net_plugin/Sources/authorize_net_plugin/Messages.g.swift',
    ],
  ),
)
/// The card and merchant details needed to request a payment nonce.
class TokenRequest {
  TokenRequest({
    required this.env,
    required this.cardNumber,
    required this.expirationMonth,
    required this.expirationYear,
    required this.apiLoginId,
    required this.clientId,
    this.cardCvv,
    this.zipCode,
    this.cardHolderName,
  });

  /// `production` for the live environment, anything else for the sandbox.
  String env;
  String cardNumber;

  /// Two digits, `MM`.
  String expirationMonth;

  /// `YY` or `YYYY`.
  String expirationYear;
  String apiLoginId;

  /// The merchant's public client key.
  String clientId;

  /// Optional. Absent when null; the SDK validates it when supplied.
  String? cardCvv;

  /// Optional. Absent when null; the SDK validates it when supplied.
  String? zipCode;

  /// Optional. Absent when null; the SDK validates it when supplied.
  String? cardHolderName;
}

@HostApi()
abstract class AuthorizeNetPluginApi {
  /// Asks the Authorize.Net Accept SDK for a payment nonce (the opaque data
  /// value) for the card in [request].
  @async
  String authorizeNetToken(TokenRequest request);
}
