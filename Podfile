workspace 'THLHawEye.xcworkspace'
platform :tvos, '17.0'

use_frameworks!

target 'THLHawEye' do
  project 'THLHawEye.xcodeproj'
  pod 'THLEyeChartFramework', :path => '.'
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '2.3.0'

  target 'THLEyeChartTests' do
    inherit! :search_paths
  end
end

target 'THLHawEyeTopShelf' do
  project 'THLHawEye.xcodeproj'
  pod 'THLTVTopShelf', :git => 'https://github.com/never88gone/THLTVTopShelf.git', :tag => '2.3.0'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['TVOS_DEPLOYMENT_TARGET'] = '17.0'
      config.build_settings['SWIFT_VERSION'] = '5.9'
      config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
      config.build_settings['CODE_SIGNING_REQUIRED'] = 'NO'
      config.build_settings['CODE_SIGN_IDENTITY'] = ''
      if target.name == 'THLEyeChartFramework' && config.name == 'Debug'
        config.build_settings['ENABLE_TESTABILITY'] = 'YES'
      end
      if target.name == 'THLTVTopShelf'
        config.build_settings['APPLICATION_EXTENSION_API_ONLY'] = 'NO'
      end
    end
    if target.name == 'THLTVTopShelf-THLTVTopShelfResources' && target.respond_to?(:resources_build_phase)
      target.resources_build_phase.files.to_a.each do |bf|
        p = bf.file_ref ? bf.file_ref.path.to_s : ''
        if p.end_with?('.jpg') || p.include?('TopShelfImages')
          target.resources_build_phase.remove_build_file(bf)
        end
      end
    end
  end
end
