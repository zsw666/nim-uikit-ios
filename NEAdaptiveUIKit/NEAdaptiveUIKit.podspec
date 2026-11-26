require_relative '../PodConfigs/config_podspec.rb'

# 发布二进制后再补默认制品地址（当前没有 9.x 制品，默认走源码路径）。
adaptive_default_artifact_url = "https://yx-web-nosdn.netease.im/xkit/IMUIKit/9.8.0/1795689271/NEAdaptiveUIKit_iOS_v9.8.0.framework.zip?download=NEAdaptiveUIKit_iOS_v9.8.0.framework.zip"
adaptive_artifact_url = ENV['NEADAPTIVE_UIKIT_ARTIFACT_URL'] || adaptive_default_artifact_url

Pod::Spec.new do |s|
  s.name             = 'NEAdaptiveUIKit'
  s.version          = YXConfig.imuikit_version
  s.summary          = 'Adaptive UIKit presentation containers for IMUIKit.'
  s.homepage         = YXConfig.homepage
  s.license          = YXConfig.license
  s.author           = YXConfig.author
  s.ios.deployment_target = '15.0'
  s.swift_version = '5.9'
  if ENV['USE_SOURCE_FILES'] == 'true' || adaptive_artifact_url.nil?
    s.source = { :git => 'https://github.com/netease-kit/nim-uikit-ios.git', :tag => "v#{s.version}" }
    s.source_files = 'NEAdaptiveUIKit/Classes/**/*.swift'
  else
    s.source = { :http => adaptive_artifact_url }
    s.vendored_frameworks = 'NEAdaptiveUIKit.xcframework'
  end
  YXConfig.pod_target_xcconfig(s)
end
