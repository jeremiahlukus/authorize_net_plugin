// Runs in a full Flutter application, so unlike the Dart unit tests it goes
// through the native side of the plugin and the real Authorize.Net sandbox.
// It needs a device or simulator and a network connection:
//
//   cd example && flutter test integration_test
//
// For more information about Flutter integration tests, see
// https://flutter.dev/to/integration-testing

import 'package:authorize_net_plugin/authorize_net_plugin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<String> requestToken({required String expirationYear}) {
    return AuthorizeNetPlugin.authorizeNetToken(
      env: 'test',
      cardNumber: '370000000000002',
      expirationMonth: '02',
      expirationYear: expirationYear,
      apiLoginId: '7594xDmRz',
      clientId:
          '34Fg4ta24e5Y6VQ8guqgUKguPLxW7EwqWWd2wSzCjwDUTN65w9SZ2Qk3p95X93cs',
    );
  }

  testWidgets('the sandbox returns a token for a valid test card', (
    WidgetTester tester,
  ) async {
    final String token = await requestToken(expirationYear: '2028');

    expect(token, isNotEmpty);
  });

  testWidgets('an expired card is reported as a PlatformException', (
    WidgetTester tester,
  ) async {
    await expectLater(
      requestToken(expirationYear: '2020'),
      throwsA(
        isA<PlatformException>()
            // The Authorize.Net message code and text, not a generic failure.
            .having((e) => e.code, 'code', startsWith('E_WC_'))
            .having((e) => e.message, 'message', isNotEmpty),
      ),
    );
  });
}
