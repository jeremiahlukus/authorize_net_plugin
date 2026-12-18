# Implementation Plan: 0001 · Recreate the plugin on the current Flutter template

- **Status:** Accepted
- **Created:** 2026-12-18

> Specification: [`spec.md`](spec.md)

## Design

**Replace, do not merge.** The tree is replaced by the output of
`flutter create --template=plugin --platforms=android,ios --org com.jparrack`
on Flutter 3.50.3. Kept from the old tree: `LICENSE`, `README.md`,
`CHANGELOG.md`, `flutter-skill.md`, `.mcp.json`, `.claude/`. Everything else,
including the committed `.idea/` trees, generated iOS files and Groovy Gradle
files, goes; the template's `.gitignore` keeps them out from now on. The Android
package (`com.jparrack.authorize_net_plugin`) and plugin class name are
unchanged, so an app's generated registrant does not change.

**One Pigeon message, one async host method (R7).** `pigeon/messages.dart`
declares `TokenRequest` (six required strings, three nullable) and
`@async String authorizeNetToken(TokenRequest request)`. Async because both SDKs
answer on a callback. A Pigeon `FlutterError` / `PigeonError` thrown or passed to
the completion arrives in Dart as `PlatformException`, which gives R4 without any
Dart code.

**Where the blank-to-absent rule lives (R3).** In `AuthorizeNetPlugin`, the
public class, before the platform interface is called, so any platform
implementation receives clean input. The native sides repeat the check
(`isNullOrBlank` / trimmed `isEmpty`) because a blank reaching the SDK is the
failure the rule exists to prevent, and a second implementation of the platform
interface could bypass the Dart class.

**The public method stays static (R1).** The template generates an instance
method. Every existing caller writes `AuthorizeNetPlugin.authorizeNetToken(...)`,
so the static form is kept and it forwards to
`AuthorizeNetPluginPlatform.instance`.

**Errors (R5).** Both platforms report `code` = the SDK's first message code
(for example `E_WC_05`) and `message` = its text. Android previously used the
fixed code `-1`; iOS previously returned the text as a success value. When the
SDK supplies no message the code is `UNKNOWN`.

**One callback per call (Android).** Each `authorizeNetToken` call creates its
own `EncryptTransactionCallback` that closes over that call's Pigeon reply. The
old single `channelResult` field is gone, so two overlapping calls cannot answer
each other. The plugin holds each pending callback in a set until it completes,
because whether the SDK holds its callback strongly is not something this plugin
should depend on.

**Context (Android).** The SDK client is built with the activity when one is
attached and the application context otherwise, so a call made from a background
engine no longer dereferences a null activity.

**Environment mapping is a pure function (R6)** on each platform
(`environmentFor(env)`), so it can be unit tested without the SDK making a
network call.

**Versions (R8).** Gradle 9.9.4 in the example's wrapper, AGP 9.5.3 and Kotlin
2.5.0 in `example/android/settings.gradle.kts` and in the plugin's own
`buildscript` block. The `android.newDsl=false` and `android.builtInKotlin=false`
flags the template writes are kept: they are how Flutter 3.50's Gradle plugin
expects AGP 9 to be configured.

**iOS layout (R9).** Sources stay where the template puts them,
`ios/authorize_net_plugin/Sources/authorize_net_plugin/`, with the podspec
pointing there and `Package.swift` deleted. Keeping the layout means adding the
package manifest later is one file, not a move.

**Example (R10).** Same behaviour the `flutter-skill.md` flows are written
against: request on launch, body text `Running on: <token or error message>`.
The `flutter_skill` dev dependency and its debug-only binding are kept.

## Rejected alternatives

- **Keep the hand-written `MethodChannel`.** It would preserve the old tests, but
  it is exactly the part the template replaced: string keys duplicated in three
  languages, and the iOS error fault was a consequence of untyped replies.
- **Keep `Package.swift`.** Flutter builds a plugin that has one with Swift
  Package Manager, where `AuthorizeNetAccept` cannot be resolved. The build
  fails for every app with SwiftPM enabled.
- **Vendor the Accept iOS SDK sources to get SwiftPM.** Turns a wrapper into a
  fork that has to track upstream security fixes for card handling.
- **Keep Java on Android (`flutter create -a java`).** Works, but Pigeon's
  Kotlin output and the template's test setup are the maintained path.
- **Stay on the template's Gradle 9.5.0 / AGP 9.3.1.** Lower risk, but not what
  was asked for. It is the fallback if the build gate fails, recorded in the spec.
- **Keep iOS returning error text as a value** for compatibility. A caller
  cannot distinguish it from a token, and it would send an error string to the
  payment API as `dataValue`.

## Constitution check

| Principle | Result | Note |
|---|---|---|
| I. Spec Before Code | pass | spec written before the tree is replaced |
| II. Every Requirement Names Its Test | pass | R1–R7 and R10 name tests; R8, R9 and R11 name the configuration line they fix, with the build gates as the proof it works |
| III. The Gates | pass | all five apply: this change touches `android/`, `ios/` and the example, so both builds are owed |
| IV. (to be written) | n/a | no project-specific principle exists yet |

No test needs the network or credentials: Dart tests use a fake platform and a
fake Pigeon API; the native tests cover the pure environment mapping only. The
real SDK call is exercised by running the example, which is a manual check.

Re-checked after the design above: pass.

## Supporting artifacts

None warranted.
