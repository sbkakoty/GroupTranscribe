post_install do |installer|
  puts 'Removing static analyzer support'
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['OTHER_CFLAGS'] = "$(inherited) -Qunused-arguments -Xanalyzer -analyzer-disable-all-checks"
    end
  end
 end

target 'ttgrouptranscribe' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for ttgrouptranscribe
  
  pod 'FirebaseAuth'
  pod 'FirebaseFirestore'
  pod 'Firebase/Crashlytics', '~> 10.3.0'
  #pod 'googleapis', :path => '.'
  pod 'Alamofire'
end
