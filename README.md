# authorize_net_plugin

A simple wrapper around the Authorize.Net Accept SDKs for Android and iOS. It turns card details into a payment nonce, so the card number never reaches your server.

## Requirements

| | Minimum |
| --- | --- |
| Flutter | 3.50 (Dart 3.14) |
| Android | `minSdk` 26 |
| iOS | 15.0, CocoaPods |

Apps on an older Flutter can stay on version 0.2.0.

## Upgrading from 0.2.0

The call itself is unchanged, but three things are different in 1.0.0:

- **iOS errors now throw.** 0.2.0 returned the error text on iOS as if it were
  the token. It now throws a `PlatformException`, as Android always has. If
  your iOS code checked the returned string for an error, catch the exception
  instead. See [Errors](#errors).
- **Error codes changed.** The exception's `code` is the Authorize.Net message
  code (for example `E_WC_08`) on both platforms. Android used to report `-1`.
- **Minimum versions went up**, to the ones in the table above.

## Setting up

### Android

The plugin already declares the Authorize.Net SDK dependency for you, but the
SDK is published on jitpack, so your app has to add that repository. In
`android/build.gradle.kts`:

```kotlin
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}
```

If your app still uses Groovy build files, the same thing in
`android/build.gradle` is:

```groovy
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url "https://jitpack.io" }
    }
}
```

The SDK still depends on the old Android support library, so Jetifier has to be
on. In `android/gradle.properties`:

```properties
android.useAndroidX=true
android.enableJetifier=true
```

The SDK declares its own app label, so your app's has to win. In
`android/app/src/main/AndroidManifest.xml`, add the `tools` namespace to the
`<manifest>` tag and `tools:replace` to the `<application>` tag:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <application
        tools:replace="android:label"
        android:label="your_app"
```

Set `minSdk = 26` or higher in `android/app/build.gradle.kts` (`minSdk 26` in a
Groovy `android/app/build.gradle`).

### iOS

Nothing to add: the plugin brings in the `AuthorizeNetAccept` pod. It is
CocoaPods only, because the Authorize.Net Accept SDK is not published as a
Swift package.

## How to use

Add it to your `pubspec.yaml`:

```yaml
dependencies:
  authorize_net_plugin: ^1.0.0
```

Ask for the card token (the payment nonce):

```dart
import 'package:authorize_net_plugin/authorize_net_plugin.dart';

final String authorizeNetToken = await AuthorizeNetPlugin.authorizeNetToken(
          env: 'test',
          cardNumber: '370000000000002',
          expirationMonth: '02',
          expirationYear: '2028',
          cardCvv: '900',
          zipCode: '30028',
          cardHolderName: 'Jeremiah',
          apiLoginId: '7594xDmRz',
          clientId:
              '34Fg4ta24e5Y6VQ8guqgUKguPLxW7EwqWWd2wSzCjwDUTN65w9SZ2Qk3p95X93cs');
```

### Required and optional fields

`cardCvv`, `zipCode` and `cardHolderName` are optional in the underlying
Android and iOS SDKs, so they are optional here too. Omit the ones you don't
collect (an empty or blank string is treated the same as omitting it):

```dart
final String authorizeNetToken = await AuthorizeNetPlugin.authorizeNetToken(
          env: 'test',
          cardNumber: '370000000000002',
          expirationMonth: '02',
          expirationYear: '2028',
          apiLoginId: '7594xDmRz',
          clientId:
              '34Fg4ta24e5Y6VQ8guqgUKguPLxW7EwqWWd2wSzCjwDUTN65w9SZ2Qk3p95X93cs');
```

| Field | Required | Notes |
| --- | --- | --- |
| `env` | yes | `production` for live, anything else for sandbox |
| `cardNumber` | yes | |
| `expirationMonth` | yes | `MM` |
| `expirationYear` | yes | `YY` or `YYYY` |
| `apiLoginId` | yes | |
| `clientId` | yes | Public client key |
| `cardCvv` | no | Validated by the SDK when supplied |
| `zipCode` | no | Validated by the SDK when supplied |
| `cardHolderName` | no | Validated by the SDK when supplied |

### Errors

When the SDK rejects the request, on either platform, the call throws a
`PlatformException`. Its `code` is the Authorize.Net message code and its
`message` is the message text:

```dart
import 'package:flutter/services.dart';

try {
  authorizeNetToken = await AuthorizeNetPlugin.authorizeNetToken(...);
} on PlatformException catch (e) {
  // e.code    -> 'E_WC_08'
  // e.message -> 'Expiration date must be in the future.'
}
```

## Using the token

The token is the `dataValue` of the `opaqueData` in the
`createTransactionRequest` your server sends to Authorize.Net. Send the token to
your server and make that request there, so the transaction key stays off the
device:

```
   {
    "createTransactionRequest": {
        "merchantAuthentication": {
            "name": "YOUR_API_LOGIN_ID",
            "transactionKey": "YOUR_TRANSACTION_KEY"
        },
        "refId": "123456",
        "transactionRequest": {
            "transactionType": "authCaptureTransaction",
            "amount": "5",
            "payment": {
                "opaqueData": {
                    "dataDescriptor": "COMMON.ACCEPT.INAPP.PAYMENT",
                    "dataValue": authorizeNetToken
                }
            }
        }
    }
}
```