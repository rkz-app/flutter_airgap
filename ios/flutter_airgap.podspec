#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_airgap.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_airgap'
  s.version          = '0.0.1'
  s.summary          = 'Wrapper over AirgapKit iOS and AirgapSDK Kotlin, to start airgap screens'
  s.description      = <<-DESC
Wrapper over AirgapKit iOS and AirgapSDK Kotlin, to start airgap screens
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'flutter_airgap/Sources/flutter_airgap/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'flutter_airgap_privacy' => ['flutter_airgap/Sources/flutter_airgap/PrivacyInfo.xcprivacy']}
end
