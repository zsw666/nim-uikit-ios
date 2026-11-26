
// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import Foundation
import NECommonKit
import NIMSDK

@objcMembers
open class MessageRichTextModel: MessageTextModel {
  public var titleAttributeStr: NSMutableAttributedString?
  public var titleTextHeight: CGFloat = 0

  private var bodyIsEmpty = true

  /// Fun 皮肤富文本标题左右各比正文多 5.2pt 内边距（funMargin），
  /// 测量标题时预留同等安全宽度，避免标题在气泡内多折一行后被固定高度裁切。
  private static let titleTailSafety: CGFloat = 6

  private static var titleFont: UIFont {
    UIFont.systemFont(ofSize: NEKitChatConfig.shared.ui.messageProperties.messageTextSize, weight: .semibold)
  }

  public required init(message: NIMMessage?) {
    guard let data = NECustomAttachment.dataOfCustomMessage(message: message),
          let title = data["title"] as? String else {
      super.init(message: message)
      return
    }

    let body = (data["body"] as? String) ?? ""
    message?.text = body
    super.init(message: message)
    type = .custom
    bodyIsEmpty = body.isEmpty

    titleAttributeStr = NEEmotionTool.getAttWithStr(
      str: title,
      font: Self.titleFont
    )

    // 标题和正文共用同一内容列宽度；不能再用全局屏幕宽度，否则展开态会超出气泡最大宽度。
    let textSize = titleAttributeStr?.finalSize(
      Self.titleFont,
      CGSize(width: max(16, messageMaxSize.width - Self.titleTailSafety),
             height: CGFloat.greatestFiniteMagnitude)
    ) ?? .zero
    titleTextHeight = textSize.height
    contentSize = CGSize(
      width: max(contentSize.width, textSize.width + chat_content_margin * 2 + Self.titleTailSafety),
      height: contentSize.height + titleTextHeight +
        (bodyIsEmpty ? 0 : chat_content_margin)
    )
    height = contentSize.height + chat_content_margin * 2 + fullNameHeight
  }

  /// 内容列宽度变化时，正文和标题都要按新宽度重算。
  /// 父类只重算正文，会把只有标题的消息宽度重置为正文宽度（约 16pt），导致气泡被压扁。
  open override func recalculateForViewport() {
    guard !isRevoked else { return }
    let previousTitleHeight = titleTextHeight
    super.recalculateForViewport()
    guard titleAttributeStr != nil else { return }

    let textSize = titleAttributeStr?.finalSize(
      Self.titleFont,
      CGSize(width: max(16, messageMaxSize.width - Self.titleTailSafety),
             height: CGFloat.greatestFiniteMagnitude)
    ) ?? .zero
    titleTextHeight = textSize.height
    contentSize.width = max(
      contentSize.width,
      textSize.width + chat_content_margin * 2 + Self.titleTailSafety
    )

    let delta = titleTextHeight - previousTitleHeight
    if abs(delta) > 0.01 {
      contentSize.height += delta
      height += delta
    }
  }
}
