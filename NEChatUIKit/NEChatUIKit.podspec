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
  
  if ENV["USE_SOURCE_FILES"] == "true"
    s.source = { :git => "https://github.com/netease-kit/" }
    s.source_files = 'NEChatUIKit/Classes/**/*'
    s.resource = 'NEChatUIKit/Assets/**/*'
    s.dependency NEChatKit.name
    s.dependency NECommonUIKit.name
    s.dependency NECommonKit.name
    s.dependency MJRefresh.name
    s.dependency 'SDWebImageWebPCoder'
    s.dependency 'SDWebImageSVGKitPlugin'
    s.dependency LottieOC.name, LottieOC.version
  else
    s.source = { :http => "https://yx-web-nosdn.netease.im/xkit/IMUIKit/9.8.0/1795689271/NEChatUIKit_iOS_v9.8.0.framework.zip?download=NEChatUIKit_iOS_v9.8.0.framework.zip" }
    
    s.subspec 'NOS' do |nos|
      nos.vendored_frameworks = 'NEChatUIKit.xcframework'
      nos.dependency NEChatKit.NOS, YXConfig.imuikit_version
      nos.dependency NECommonUIKit.name, NECommonUIKit.version
      nos.dependency MJRefresh.name, MJRefresh.version
      nos.dependency 'SDWebImageWebPCoder'
      nos.dependency 'SDWebImageSVGKitPlugin'
      nos.dependency LottieOC.name, LottieOC.version
    end
    
    s.subspec 'NOS_Special' do |nos|
      nos.vendored_frameworks = 'NEChatUIKit.xcframework'
      nos.dependency NEChatKit.NOS_Special, YXConfig.imuikit_version
      nos.dependency NECommonUIKit.name, NECommonUIKit.version
      nos.dependency MJRefresh.name
      nos.dependency 'SDWebImageWebPCoder'
      nos.dependency 'SDWebImageSVGKitPlugin'
      nos.dependency LottieOC.name
    end
    
    s.subspec 'FCS' do |fcs|
      fcs.vendored_frameworks = 'NEChatUIKit.xcframework'
      fcs.dependency NEChatKit.FCS, YXConfig.imuikit_version
      fcs.dependency NECommonUIKit.name, NECommonUIKit.version
      fcs.dependency MJRefresh.name, MJRefresh.version
      fcs.dependency 'SDWebImageWebPCoder'
      fcs.dependency 'SDWebImageSVGKitPlugin'
      fcs.dependency LottieOC.name, LottieOC.version
    end
    
    s.subspec 'FCS_Special' do |fcs|
      fcs.vendored_frameworks = 'NEChatUIKit.xcframework'
      fcs.dependency NEChatKit.FCS_Special, YXConfig.imuikit_version
      fcs.dependency NECommonUIKit.name, NECommonUIKit.version
      fcs.dependency MJRefresh.name
      fcs.dependency 'SDWebImageWebPCoder'
      fcs.dependency 'SDWebImageSVGKitPlugin'
      fcs.dependency LottieOC.name
    end
    s.default_subspecs = 'NOS'
  end

  YXConfig.pod_target_xcconfig(s)
end
