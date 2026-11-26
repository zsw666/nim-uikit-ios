# ---------- NEChatKit ----------
module NEChatKit
  def self.use_path
    true
  end

  def self.name
    "NEChatKit"
  end

  def self.version
    YXConfig.imuikit_version
  end

  def self.path
    "NEChatKit/NEChatKit.podspec"
  end

  def self.NOS
    "NEChatKit/NOS"
  end

  def self.FCS
    "NEChatKit/FCS"
  end

  def self.NOS_Special
    "NEChatKit/NOS_Special"
  end

  def self.FCS_Special
    "NEChatKit/FCS_Special"
  end

  def self.install(pod)
    if NEChatKit.use_path
      puts "NEChatKit use path"
      pod.pod NEChatKit.name, :path => NEChatKit.path
    else
      puts "NEChatKit use http"
      pod.pod NEChatKit.name, NEChatKit.version
    end
  end
end

# ---------- NEChatUIKit ----------
module NEChatUIKit
  def self.use_path
    true
  end

  def self.name
    "NEChatUIKit"
  end

  def self.version
    YXConfig.imuikit_version
  end

  def self.path
    "IMUIKitSwift/NEChatUIKit/NEChatUIKit.podspec"
  end

  def self.NOS
    "NEChatUIKit/NOS"
  end

  def self.FCS
    "NEChatUIKit/FCS"
  end

  def self.NOS_Special
    "NEChatUIKit/NOS_Special"
  end

  def self.FCS_Special
    "NEChatUIKit/FCS_Special"
  end

  def self.install(pod)
    if NEChatUIKit.use_path
      puts "NEChatUIKit use path"
      pod.pod NEChatUIKit.name, :path => NEChatUIKit.path
    else
      puts "NEChatUIKit use http"
      pod.pod NEChatUIKit.name, NEChatUIKit.version
    end
  end
end

# ---------- NEContactKit ----------
module NEContactKit
  def self.use_path
    true
  end

  def self.name
    "NEContactKit"
  end

  def self.version
    "9.6.0"
  end

  def self.path
    "IMUIKitSwift/NEContactKit/NEContactKit.podspec"
  end

  def self.install(pod)
    if NEContactKit.use_path
      puts "NEContactKit use path"
      pod.pod NEContactKit.name, :path => NEContactKit.path
    else
      puts "NEContactKit use http"
      pod.pod NEContactKit.name, NEContactKit.version
    end
  end
end

# ---------- NEContactUIKit ----------
module NEContactUIKit
  def self.use_path
    true
  end

  def self.name
    "NEContactUIKit"
  end

  def self.version
    YXConfig.imuikit_version
  end

  def self.path
    "IMUIKitSwift/NEContactUIKit/NEContactUIKit.podspec"
  end

  def self.install(pod)
    if NEContactUIKit.use_path
      puts "NEContactUIKit use path"
      pod.pod NEContactUIKit.name, :path => NEContactUIKit.path
    else
      puts "NEContactUIKit use http"
      pod.pod NEContactUIKit.name, NEContactUIKit.version
    end
  end
end

# ---------- NEConversationKit ----------
module NEConversationKit
  def self.use_path
    true
  end

  def self.name
    "NEConversationKit"
  end

  def self.version
    "9.6.0"
  end

  def self.path
    "IMUIKitSwift/NEConversationKit/NEConversationKit.podspec"
  end

  def self.install(pod)
    if NEConversationKit.use_path
      puts "NEConversationKit use path"
      pod.pod NEConversationKit.name, :path => NEConversationKit.path
    else
      puts "NEConversationKit use http"
      pod.pod NEConversationKit.name, NEConversationKit.version
    end
  end
end

# ---------- NEConversationUIKit ----------
module NEConversationUIKit
  def self.use_path
    true
  end

  def self.name
    "NEConversationUIKit"
  end

  def self.version
    YXConfig.imuikit_version
  end

  def self.path
    "IMUIKitSwift/NEConversationUIKit/NEConversationUIKit.podspec"
  end

  def self.install(pod)
    if NEConversationUIKit.use_path
      puts "NEConversationUIKit use path"
      pod.pod NEConversationUIKit.name, :path => NEConversationUIKit.path
    else
      puts "NEConversationUIKit use http"
      pod.pod NEConversationUIKit.name, NEConversationUIKit.version
    end
  end
end

# ---------- NETeamKit ----------
module NETeamKit
  def self.use_path
    true
  end

  def self.name
    "NETeamKit"
  end

  def self.version
    "9.6.0"
  end

  def self.path
    "IMUIKitSwift/NETeamKit/NETeamKit.podspec"
  end

  def self.install(pod)
    if NETeamKit.use_path
      puts "NETeamKit use path"
      pod.pod NETeamKit.name, :path => NETeamKit.path
    else
      puts "NETeamKit use http"
      pod.pod NETeamKit.name, NETeamKit.version
    end
  end
end

# ---------- NETeamUIKit ----------
module NETeamUIKit
  def self.use_path
    true
  end

  def self.name
    "NETeamUIKit"
  end

  def self.version
    YXConfig.imuikit_version
  end

  def self.path
    "IMUIKitSwift/NETeamUIKit/NETeamUIKit.podspec"
  end

  def self.install(pod)
    if NETeamUIKit.use_path
      puts "NETeamUIKit use path"
      pod.pod NETeamUIKit.name, :path => NETeamUIKit.path
    else
      puts "NETeamUIKit use http"
      pod.pod NETeamUIKit.name, NETeamUIKit.version
    end
  end
end

# ---------- NEQChatKit ----------
module NEQChatKit
  def self.use_path
    true
  end

  def self.name
    "NEQChatKit"
  end

  def self.version
    YXConfig.qchatuikit_version
  end

  def self.path
    "IMUIKitSwift/NEQChatKit/NEQChatKit.podspec"
  end

  def self.NOS
    "NEQChatKit/NOS"
  end

  def self.FCS
    "NEQChatKit/FCS"
  end

  def self.NOS_Special
    "NEQChatKit/NOS_Special"
  end

  def self.FCS_Special
    "NEQChatKit/FCS_Special"
  end

  def self.install(pod)
    if NEQChatKit.use_path
      puts "NEQChatKit use path"
      pod.pod NEQChatKit.name, :path => NEQChatKit.path
    else
      puts "NEQChatKit use http"
      pod.pod NEQChatKit.name, NEQChatKit.version
    end
  end
end

# ---------- NEQChatUIKit ----------
module NEQChatUIKit
  def self.use_path
    true
  end

  def self.name
    "NEQChatUIKit"
  end

  def self.version
    YXConfig.qchatuikit_version
  end

  def self.path
    "IMUIKitSwift/NEQChatUIKit/NEQChatUIKit.podspec"
  end

  def self.install(pod)
    if NEQChatUIKit.use_path
      puts "NEQChatUIKit use path"
      pod.pod NEQChatUIKit.name, :path => NEQChatUIKit.path
    else
      puts "NEQChatUIKit use http"
      pod.pod NEQChatUIKit.name, NEQChatUIKit.version
    end
  end
end

# ---------- NEMapKit ----------
module NEMapKit
  def self.use_path
    true
  end

  def self.name
    "NEMapKit"
  end

  def self.version
    YXConfig.imuikit_version
  end

  def self.path
    "IMUIKitSwift/NEMapKit/NEMapKit.podspec"
  end

  def self.install(pod)
    if NEMapKit.use_path
      puts "NEMapKit use path"
      pod.pod NEMapKit.name, :path => NEMapKit.path
    else
      puts "NEMapKit use http"
      pod.pod NEMapKit.name, NEMapKit.version
    end
  end
end
