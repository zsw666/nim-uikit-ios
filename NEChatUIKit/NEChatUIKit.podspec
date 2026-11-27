#
#  Be sure to run `pod spec lint NEChatUIKit.podspec' to ensure this is a
#  valid spec and to remove all comments including this before submitting the s.
#
#  To learn more about Podspec attributes see https://guides.cocoapods.org/syntax/pods.html
#  To see working Podspecs in the CocoaPods repo see https://github.com/CocoaPods/Specs/
#
require_relative "../PodConfigs/config_podspec.rb"
require_relative "../PodConfigs/config_third.rb"
require_relative "../PodConfigs/config_local_core.rb"
require_relative "../PodConfigs/config_local_common.rb"
require_relative "../PodConfigs/config_local_im.rb"

Pod::Spec.new do |s|
  s.name         = 'NEChatUIKit'
  s.version      = YXConfig.imuikit_version
  s.summary      = 'Chat Module of IM.'
  s.homepage         = YXConfig.homepage
  s.license          = YXConfig.license
  s.author           = YXConfig.author
  s.ios.deployment_target = YXConfig.deployment_target
  s.swift_version = YXConfig.swift_version
  # 锁到同一代共享版本：Specs 里同时存在 v10 的 NEAdaptiveUIKit，
  # 不写版本会解析到 10.x，v9 的 NEChatUIKit 与 10.x 外壳 ABI/接线不兼容。
  s.dependency 'NEAdaptiveUIKit', YXConfig.imuikit_version
  
    s.source = { :git => "https://github.com/netease-kit/nim-uikit-ios.git", :tag => "v#{s.version}" }
    s.source_files = 'NEChatUIKit/Classes/**/*'
    s.resource = 'NEChatUIKit/Assets/**/*'
    s.dependency NEChatKit.name, YXConfig.imuikit_version
    s.dependency NECommonUIKit.name, NECommonUIKit.version
    s.dependency NECommonKit.name, NECommonKit.version
    s.dependency MJRefresh.name
    s.dependency 'SDWebImageWebPCoder'
    s.dependency 'SDWebImageSVGKitPlugin'
    s.dependency LottieOC.name, LottieOC.version

  YXConfig.pod_target_xcconfig(s)
end
