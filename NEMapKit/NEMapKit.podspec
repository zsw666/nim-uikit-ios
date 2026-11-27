#
# Be sure to run `pod lib lint NEMapKit.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#
require_relative "../PodConfigs/config_podspec.rb"
require_relative "../PodConfigs/config_third.rb"
require_relative "../PodConfigs/config_local_core.rb"
require_relative "../PodConfigs/config_local_common.rb"
require_relative "../PodConfigs/config_local_im.rb"

Pod::Spec.new do |s|
  s.name             = 'NEMapKit'
  s.version          = YXConfig.imuikit_version
  s.summary          = 'Netease XKit'
  s.homepage         = YXConfig.homepage
  s.license          = YXConfig.license
  s.author           = YXConfig.author
  s.ios.deployment_target = YXConfig.deployment_target
  s.static_framework = true
  
    s.source = { :git => "https://github.com/netease-kit/nim-uikit-ios.git", :tag => "v#{s.version}" }

    s.source_files = 'NEMapKit/Classes/**/*'
    s.dependency 'AMap2DMap'
    s.dependency 'AMapSearch'
    s.dependency 'AMapLocation'
    s.dependency NEChatUIKit.name, YXConfig.imuikit_version
    s.dependency NEChatKit.name, YXConfig.imuikit_version

  YXConfig.pod_target_xcconfig(s)
end
