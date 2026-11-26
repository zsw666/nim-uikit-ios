
// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import Foundation
import NECommonKit
import NIMSDK

@objcMembers
open class MessageTextModel: MessageContentModel {
  public var attributeStr: NSMutableAttributedString?
  public var textHeight: CGFloat = 0

  public required init(message: NIMMessage?) {
    super.init(message: message)
    type = .text

    attributeStr = NEEmotionTool.getAttWithStr(
      str: message?.text ?? "",
      font: UIFont.systemFont(ofSize: NEKitChatConfig.shared.ui.messageProperties.messageTextSize)
    )

    if let remoteExt = message?.remoteExt, let dic = remoteExt[yxAtMsg] as? [String: AnyObject] {
      for (key, value) in dic {
        if let contentDic = value as? [String: AnyObject] {
          if let array = contentDic[atSegmentsKey] as? [AnyObject] {
            if let models = NSArray.yx_modelArray(with: MessageAtInfoModel.self, json: array) as? [MessageAtInfoModel] {
              for model in models {
                if attributeStr?.length ?? 0 > model.end {
                  attributeStr?.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.ne_blueText, range: NSMakeRange(model.start, model.end - model.start + atRangeOffset))
                }
              }
            }
          }
        }
      }
    }

    measureTextSize()
    height = contentSize.height + chat_content_margin * 2 + fullNameHeight
  }

  /// 只算文本尺寸；行高由调用方补齐，viewport 重算时只调整增量
  private func measureTextSize() {
    let font = UIFont.systemFont(ofSize: NEKitChatConfig.shared.ui.messageProperties.messageTextSize)
    let textSize = attributeStr?.finalSize(font, messageMaxSize) ?? .zero
    // 向上取整，避免小数宽度导致 label 在气泡内多折一行、文字溢出气泡。
    textHeight = ceil(textSize.height)
    contentSize = CGSize(width: ceil(textSize.width) + chat_content_margin * 2,
                         height: textHeight + chat_content_margin * 2)
  }

  open override func recalculateForViewport() {
    guard !isRevoked else { return }
    let previous = contentSize
    // 回复消息的引用行高度由 getMessageModel 加进 contentSize；
    // 这里按文本重算时要把这部分固定高度带回来，否则气泡会被压扁。
    let fixedExtra = max(0, previous.height - (textHeight + chat_content_margin * 2))
    measureTextSize()
    contentSize.height += fixedExtra
    height += contentSize.height - previous.height
  }
}
