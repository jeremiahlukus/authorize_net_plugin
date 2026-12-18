import 'package:authorize_net_plugin/authorize_net_plugin_platform_interface.dart';
import 'package:authorize_net_plugin_example/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Stands in for the native SDKs so the widget test needs no network.
class FakeAuthorizeNetPluginPlatform
    with MockPlatformInterfaceMixin
    implements AuthorizeNetPluginPlatform {
  FakeAuthorizeNetPluginPlatform({this.token = 'token', this.error});

  final String token;
  final PlatformException? error;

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
    final PlatformException? failure = error;
    if (failure != null) throw failure;
    return token;
  }
}

void main() {
  testWidgets('shows the token after launch', (WidgetTester tester) async {
    AuthorizeNetPluginPlatform.instance = FakeAuthorizeNetPluginPlatform(
      token: 'opaque-data-value',
    );

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Running on: opaque-data-value\n'), findsOneWidget);
  });

  testWidgets('shows the error message when the request fails', (
    WidgetTester tester,
  ) async {
    AuthorizeNetPluginPlatform.instance = FakeAuthorizeNetPluginPlatform(
      error: PlatformException(
        code: 'E_WC_08',
        message: 'Expiration date must be in the future.',
      ),
    );

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(
      find.text('Running on: Expiration date must be in the future.\n'),
      findsOneWidget,
    );
  });
}
