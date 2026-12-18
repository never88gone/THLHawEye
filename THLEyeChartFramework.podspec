Pod::Spec.new do |s|
  s.name             = 'THLEyeChartFramework'
  s.version          = '0.0.1'
  s.summary          = 'Standard logarithmic eye chart calibration and vision self-test framework for Apple tvOS.'
  s.description      = 'Provides physical TV size and viewing distance optotype scaling, guided monocular vision testing, and Top Shelf integration.'
  s.homepage         = 'https://github.com/never88gone/THLHawEye'
  s.license          = { :type => 'MIT' }
  s.author           = { 'never88gone' => 'support@thltv.com' }
  s.source           = { :git => 'https://github.com/never88gone/THLHawEye.git', :tag => s.version.to_s }

  s.platform         = :tvos, '17.0'
  s.swift_versions   = ['5.9']
  s.requires_arc     = true

  s.source_files     = 'THLEyeChartFramework/Sources/THLEyeChartFramework/**/*.swift'
  s.resource_bundles = {
    'THLEyeChartFrameworkResources' => ['THLEyeChartFramework/Resources/**/*']
  }

  s.frameworks       = 'SwiftUI', 'UIKit'
  s.dependency       'THLTVTopShelf'
end
