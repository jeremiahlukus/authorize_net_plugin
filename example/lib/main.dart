import 'dart:async';

import 'package:authorize_net_plugin/authorize_net_plugin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_skill/flutter_skill.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Lets the flutter-skill tooling drive the app. See flutter-skill.md.
  if (kDebugMode) FlutterSkillBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _result = 'Unknown';

  @override
  void initState() {
    super.initState();
    requestToken();
  }

  /// Asks the Authorize.Net sandbox for a payment nonce for a test card.
  Future<void> requestToken() async {
    String result;
    try {
      // Public sandbox credentials and an Authorize.Net test card.
      result = await AuthorizeNetPlugin.authorizeNetToken(
        env: 'test',
        cardNumber: '370000000000002',
        expirationMonth: '02',
        expirationYear: '2028',
        cardCvv: '900',
        zipCode: '30028',
        cardHolderName: 'Jeremiah',
        apiLoginId: '7594xDmRz',
        clientId:
            '34Fg4ta24e5Y6VQ8guqgUKguPLxW7EwqWWd2wSzCjwDUTN65w9SZ2Qk3p95X93cs',
      );
    } on PlatformException catch (e) {
      // The SDK rejected the request: `code` is the Authorize.Net message code.
      result = e.message ?? e.code;
    }

    // If the widget was removed from the tree while the request was in flight,
    // discard the reply instead of calling setState on a dead widget.
    if (!mounted) return;

    setState(() {
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Plugin example app')),
        body: Center(child: Text('Running on: $_result\n')),
      ),
    );
  }
}
