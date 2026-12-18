import AuthorizeNetAccept
import Flutter
import UIKit

public class AuthorizeNetPlugin: NSObject, FlutterPlugin, AuthorizeNetPluginApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = AuthorizeNetPlugin()
    AuthorizeNetPluginApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  /// `production` is the live environment; anything else is the sandbox.
  static func environment(for env: String) -> AcceptSDKEnvironment {
    return env == "production" ? .ENV_LIVE : .ENV_TEST
  }

  /// Nil when the value is missing or blank, so the SDK is not given it.
  static func presentOrNil(_ value: String?) -> String? {
    guard let value = value,
      !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    else { return nil }
    return value
  }

  func authorizeNetToken(request: TokenRequest) async throws -> String {
    guard let handler = AcceptSDKHandler(environment: Self.environment(for: request.env)) else {
      throw PigeonError(
        code: "NO_HANDLER", message: "Could not create the Authorize.Net SDK handler.",
        details: nil)
    }

    let sdkRequest = AcceptSDKRequest()
    sdkRequest.merchantAuthentication.name = request.apiLoginId
    sdkRequest.merchantAuthentication.clientKey = request.clientId

    let token = sdkRequest.securePaymentContainerRequest.webCheckOutDataType.token
    token.cardNumber = request.cardNumber
    token.expirationMonth = request.expirationMonth
    token.expirationYear = request.expirationYear
    // Optional in the Accept SDK. Only set when present: the SDK validates any
    // value it is given and rejects a blank one.
    token.cardCode = Self.presentOrNil(request.cardCvv)
    token.zip = Self.presentOrNil(request.zipCode)
    token.fullName = Self.presentOrNil(request.cardHolderName)

    return try await withCheckedThrowingContinuation { continuation in
      // A continuation must be resumed exactly once, whatever the SDK does.
      var answered = false
      func answer(_ result: Result<String, Error>) {
        DispatchQueue.main.async {
          guard !answered else { return }
          answered = true
          continuation.resume(with: result)
        }
      }

      handler.getTokenWithRequest(
        sdkRequest,
        successHandler: { response in
          answer(.success(response.getOpaqueData().getDataValue()))
        },
        failureHandler: { error in
          // A failure is an error, never a value: the caller must be able to
          // tell an error message from a token.
          let first = error.getMessages().getMessages().first
          answer(
            .failure(
              PigeonError(
                code: first?.getCode() ?? "UNKNOWN",
                message: first?.getText() ?? "Authorize.Net returned an error without a message.",
                details: nil)))
        })
    }
  }
}
