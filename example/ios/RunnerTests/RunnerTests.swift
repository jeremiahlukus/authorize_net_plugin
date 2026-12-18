import AuthorizeNetAccept
import Flutter
import Testing
import UIKit

@testable import authorize_net_plugin

// Unit tests of the Swift side that need neither a device nor the network.
//
// See https://developer.apple.com/xcode/swift-testing/ for more information about using
// Swift Testing.

struct RunnerTests {

  @Test("production selects the live environment")
  func productionSelectsLive() {
    #expect(AuthorizeNetPlugin.environment(for: "production") == .ENV_LIVE)
  }

  @Test("anything else selects the sandbox")
  func anythingElseSelectsSandbox() {
    for env in ["test", "sandbox", "", "PRODUCTION"] {
      #expect(AuthorizeNetPlugin.environment(for: env) == .ENV_TEST)
    }
  }

  @Test("missing and blank optional values are dropped")
  func blankValuesAreDropped() {
    #expect(AuthorizeNetPlugin.presentOrNil(nil) == nil)
    #expect(AuthorizeNetPlugin.presentOrNil("") == nil)
    #expect(AuthorizeNetPlugin.presentOrNil("   ") == nil)
    #expect(AuthorizeNetPlugin.presentOrNil("900") == "900")
  }

}
