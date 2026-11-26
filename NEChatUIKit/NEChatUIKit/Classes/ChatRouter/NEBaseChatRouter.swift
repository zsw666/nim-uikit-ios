
// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import Foundation
import NECommonKit
import NIMSDK
import SDWebImage
import SDWebImageSVGKitPlugin
import SDWebImageWebPCoder

@objcMembers
open class ChatRouter: NSObject {
  /// 宿主提供的会话呈现钩子。
  ///
  /// 路由默认把聊天页 push 到调用方所在的导航栈；折叠屏双栏下，通讯录详情、
  /// 搜索结果等入口位于共享详情列，直接 push 会只换右列、不切分区。宿主
  /// 返回 true 表示已自行呈现（切换到会话分区并在右列打开聊天），路由不再 push。
  public static var conversationPresentationHandler: ((String, [String: Any]) -> Bool)?

  /// 在聊天路由执行前询问宿主。
  public static func presentConversationIfHandled(route: String,
                                                  parameters: [String: Any]) -> Bool {
    guard Thread.isMainThread, let handler = conversationPresentationHandler else { return false }
    return handler(route, parameters)
  }

  public static func setupInit() {
    NIMKitFileLocationHelper.setStaticAppkey(NIMSDK.shared().appKey())
    NIMKitFileLocationHelper.setStaticUserId(NIMSDK.shared().loginManager.currentAccount())
    let webpCoder = SDImageWebPCoder()
    SDImageCodersManager.shared.addCoder(webpCoder)
    let svgCoder = SDImageSVGKCoder.shared
    SDImageCodersManager.shared.addCoder(svgCoder)
  }
}
