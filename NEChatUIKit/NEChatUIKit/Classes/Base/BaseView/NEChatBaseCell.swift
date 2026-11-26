
// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import NECommonKit
import UIKit

/// 非 `NEChatBaseCell` 子类（系统提示、Pin 列表）也能接收内容列几何
public protocol NEChatViewportAware: AnyObject {
  var chatViewport: NEChatViewport? { get set }
  func viewportDidChange()
}

@objcMembers
open class NEChatBaseCell: UITableViewCell, NEChatViewportAware {
  override public init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
  }

  public required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  open func uploadProgress(byRight: Bool, _ progress: Float) {
    fatalError("override in sub class")
  }

  open func setModel(_ model: MessageContentModel) {}
  open func setModel(_ model: MessageContentModel, _ isSend: Bool = false) {}

  // MARK: - Viewport

  /// 当前内容列几何；为空时回退全局宽度（非折叠屏 / 未接线场景）
  public var chatViewport: NEChatViewport?

  public var chatBubbleMaxWidth: CGFloat {
    chatViewport?.maximumBubbleWidth ?? chat_content_maxW
  }

  public var chatTextMaxWidth: CGFloat {
    chatViewport?.maximumTextWidth ?? chat_text_maxW
  }

  open func applyViewport(_ viewport: NEChatViewport?) {
    chatViewport = viewport
    viewportDidChange()
  }

  /// 子类在此更新依赖宽度的约束常量 / 重排内部布局
  open func viewportDidChange() {}
}
