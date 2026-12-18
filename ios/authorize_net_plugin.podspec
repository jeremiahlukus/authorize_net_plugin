#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint authorize_net_plugin.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'authorize_net_plugin'
  s.version          = '1.0.1'
  s.summary          = 'Flutter wrapper around the Authorize.Net Accept SDK.'
  s.description      = <<-DESC
Turns card details into an Authorize.Net payment nonce using the Accept SDK.
                       DESC
  s.homepage         = 'https://github.com/jeremiahlukus/authorize_net_plugin'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Jeremiah Parrack' => 'https://github.com/jeremiahlukus' }
  s.source           = { :path => '.' }
  s.source_files = 'authorize_net_plugin/Sources/authorize_net_plugin/**/*'
  s.dependency 'Flutter'
  # CocoaPods only: the Accept SDK has no Swift package, which is why this
  # plugin ships no Package.swift.
  s.dependency 'AuthorizeNetAccept'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'authorize_net_plugin_privacy' => ['authorize_net_plugin/Sources/authorize_net_plugin/PrivacyInfo.xcprivacy']}
end
