// Copyright (c) 2026 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license.

import UIKit

/// Geometry for one message surface. Customers can override a model's
/// `applyViewport` to measure custom content without consulting screen globals.
@objcMembers
public final class NEChatViewport: NSObject {
  public let contentWidth: CGFloat
  public let maximumBubbleWidth: CGFloat
  public let maximumTextWidth: CGFloat
  public let maximumAudioWidth: CGFloat

  /// - Parameter legacyLayout: 普通 iPhone（未启用自适应外壳）沿用 v9 的 136 气泡边距
  ///   与 265 语音上限；自适应列内使用 v10 的 156 边距和列宽钳制。
  public init(contentWidth: CGFloat, legacyLayout: Bool = false) {
    let width = contentWidth.isFinite && contentWidth > 0 ? contentWidth : kScreenWidth
    self.contentWidth = width
    if legacyLayout {
      maximumBubbleWidth = max(32, width - 136)
      maximumTextWidth = max(16, maximumBubbleWidth - 2 * chat_content_margin)
      maximumAudioWidth = width <= 325 ? 230 : 265
    } else {
      maximumBubbleWidth = max(32, width - 156)
      maximumTextWidth = max(16, maximumBubbleWidth - 2 * chat_content_margin)
      maximumAudioWidth = min(maximumBubbleWidth, width <= 325 ? 230 : 265)
    }
    super.init()
  }
}
