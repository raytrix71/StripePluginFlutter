Pod::Spec.new do |s|
  s.name             = 'stripe_flutterflow'
  s.version          = '0.1.0'
  s.summary          = 'FlutterFlow plugin providing native Stripe PaymentSheet integration.'
  s.description      = <<-DESC
Stripe FlutterFlow plugin bridging the Stripe iOS and Android SDKs through Flutter
method channels to expose a PaymentSheet-first integration model.
  DESC
  s.homepage         = 'https://docs.flutterflow.io/concepts/advanced/method-channels/'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'FlutterFlow' => 'support@flutterflow.io' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.platform         = :ios, '13.0'
  s.swift_version    = '5.0'

  s.dependency 'Flutter'
  s.dependency 'StripePaymentSheet', '~> 23.25.0'

  s.resources = ['Resources/**/*']

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64'
  }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
end
