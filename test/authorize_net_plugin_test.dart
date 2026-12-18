import 'package:authorize_net_plugin/authorize_net_plugin.dart';
import 'package:authorize_net_plugin/authorize_net_plugin_pigeon.dart';
import 'package:authorize_net_plugin/authorize_net_plugin_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Records what the plugin hands to the platform, and answers with [token] or
/// throws [error].
class FakeAuthorizeNetPluginPlatform
    with MockPlatformInterfaceMixin
    implements AuthorizeNetPluginPlatform {
  String token = 'token';
  Object? error;
  Map<String, String?>? received;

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
  }) async {
    received = <String, String?>{
      'env': env,
      'cardNumber': cardNumber,
      'expirationMonth': expirationMonth,
      'expirationYear': expirationYear,
      'apiLoginId': apiLoginId,
      'clientId': clientId,
      'cardCvv': cardCvv,
      'zipCode': zipCode,
      'cardHolderName': cardHolderName,
    };
    final Object? failure = error;
    if (failure != null) throw failure;
    return token;
  }
}

void main() {
  final AuthorizeNetPluginPlatform initialPlatform =
      AuthorizeNetPluginPlatform.instance;
  late FakeAuthorizeNetPluginPlatform platform;

  setUp(() {
    platform = FakeAuthorizeNetPluginPlatform();
    AuthorizeNetPluginPlatform.instance = platform;
  });

  Future<String> requestToken({
    String? cardCvv,
    String? zipCode,
    String? cardHolderName,
  }) {
    return AuthorizeNetPlugin.authorizeNetToken(
      env: 'production',
      cardNumber: '5555555555554444',
      expirationMonth: '06',
      expirationYear: '2030',
      apiLoginId: 'login',
      clientId: 'client-key',
      cardCvv: cardCvv,
      zipCode: zipCode,
      cardHolderName: cardHolderName,
    );
  }

  test('PigeonAuthorizeNetPlugin is the default instance', () {
    expect(initialPlatform, isA<PigeonAuthorizeNetPlugin>());
  });

  group('authorizeNetToken', () {
    test('returns the token from the platform', () async {
      platform.token = 'opaque-data-value';

      final String token = await requestToken();

      expect(token, 'opaque-data-value');
    });

    test('passes required values to the platform unchanged', () async {
      await requestToken();

      expect(platform.received, containsPair('env', 'production'));
      expect(platform.received, containsPair('cardNumber', '5555555555554444'));
      expect(platform.received, containsPair('expirationMonth', '06'));
      expect(platform.received, containsPair('expirationYear', '2030'));
      expect(platform.received, containsPair('apiLoginId', 'login'));
      expect(platform.received, containsPair('clientId', 'client-key'));
    });

    test('passes supplied optional fields to the platform unchanged', () async {
      await requestToken(
        cardCvv: '900',
        zipCode: '30028',
        cardHolderName: "John O'Brien-Smith",
      );

      expect(platform.received, containsPair('cardCvv', '900'));
      expect(platform.received, containsPair('zipCode', '30028'));
      expect(
        platform.received,
        containsPair('cardHolderName', "John O'Brien-Smith"),
      );
    });

    test(
      'sends optional fields as absent when they are not provided',
      () async {
        await requestToken();

        expect(platform.received, containsPair('cardCvv', null));
        expect(platform.received, containsPair('zipCode', null));
        expect(platform.received, containsPair('cardHolderName', null));
      },
    );

    test(
      'sends optional fields as absent when they are empty or blank',
      () async {
        await requestToken(cardCvv: '', zipCode: '   ', cardHolderName: '\t');

        expect(platform.received, containsPair('cardCvv', null));
        expect(platform.received, containsPair('zipCode', null));
        expect(platform.received, containsPair('cardHolderName', null));
      },
    );

    test('sends only the optional fields that are provided', () async {
      await requestToken(cardCvv: '123', zipCode: '');

      expect(platform.received, containsPair('cardCvv', '123'));
      expect(platform.received, containsPair('zipCode', null));
      expect(platform.received, containsPair('cardHolderName', null));
    });

    test('surfaces a platform failure as a PlatformException', () async {
      platform.error = PlatformException(
        code: 'E_WC_08',
        message: 'Expiration date must be in the future.',
      );

      await expectLater(
        requestToken(),
        throwsA(
          isA<PlatformException>()
              .having((e) => e.code, 'code', 'E_WC_08')
              .having(
                (e) => e.message,
                'message',
                'Expiration date must be in the future.',
              ),
        ),
      );
    });
  });
}
