import 'package:authorize_net_plugin/authorize_net_plugin_pigeon.dart';
import 'package:authorize_net_plugin/src/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds the Pigeon request from the arguments', () async {
    final api = FakeAuthorizeNetPluginApi();
    final plugin = PigeonAuthorizeNetPlugin(api: api);

    final String token = await plugin.authorizeNetToken(
      env: 'sandbox',
      cardNumber: '370000000000002',
      expirationMonth: '02',
      expirationYear: '2030',
      apiLoginId: 'login',
      clientId: 'client-key',
      cardCvv: '900',
    );

    expect(token, 'pigeon-token');
    final TokenRequest request = api.request!;
    expect(request.env, 'sandbox');
    expect(request.cardNumber, '370000000000002');
    expect(request.expirationMonth, '02');
    expect(request.expirationYear, '2030');
    expect(request.apiLoginId, 'login');
    expect(request.clientId, 'client-key');
    expect(request.cardCvv, '900');
    expect(request.zipCode, isNull);
    expect(request.cardHolderName, isNull);
  });

  test('lets a host error through as a PlatformException', () async {
    final api = FakeAuthorizeNetPluginApi()
      ..error = PlatformException(code: 'E_WC_05', message: 'Bad card number.');
    final plugin = PigeonAuthorizeNetPlugin(api: api);

    await expectLater(
      plugin.authorizeNetToken(
        env: 'sandbox',
        cardNumber: 'not-a-card',
        expirationMonth: '02',
        expirationYear: '2030',
        apiLoginId: 'login',
        clientId: 'client-key',
      ),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'E_WC_05'),
      ),
    );
  });
}

/// Fake implementation of the Pigeon API that records the request.
class FakeAuthorizeNetPluginApi implements AuthorizeNetPluginApi {
  TokenRequest? request;
  PlatformException? error;

  @override
  Future<String> authorizeNetToken(TokenRequest request) async {
    this.request = request;
    final PlatformException? failure = error;
    if (failure != null) throw failure;
    return 'pigeon-token';
  }

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}
