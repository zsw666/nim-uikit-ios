#
# Be sure to run `pod lib lint NEConversationUIKit.podspec' to ensure this is a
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
  s.name             = 'NEConversationUIKit'
  s.version          = YXConfig.imuikit_version
  s.summary          = 'Netease XKit'
  s.homepage         = YXConfig.homepage
  s.license          = YXConfig.license
  s.author           = YXConfig.author
  s.ios.deployment_target = YXConfig.deployment_target
  s.swift_version = YXConfig.swift_version
  
    s.source = { :git => "https://github.com/netease-kit/nim-uikit-ios.git", :tag => "v#{s.version}" }

    s.source_files = 'NEConversationUIKit/Classes/**/*'
    s.resource = 'NEConversationUIKit/Assets/**/*'
    s.dependency NECommonUIKit.name, NECommonUIKit.version
    s.dependency NEChatKit.name, YXConfig.imuikit_version

  YXConfig.pod_target_xcconfig(s)
  
end
