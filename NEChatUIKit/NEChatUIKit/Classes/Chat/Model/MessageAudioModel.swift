
// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import Foundation
import NIMSDK

@objcMembers
open class MessageAudioModel: MessageContentModel {
  public var duration: Int = 0
  public var isPlaying = false

  public required init(message: NIMMessage?) {
    super.init(message: message)
    type = .audio
    if let obj = message?.messageObject as? NIMAudioObject {
      duration = obj.duration / 1000
    }
    let width = audioWidth()
    contentSize = CGSize(width: width, height: chat_min_h)
    height = contentSize.height + chat_content_margin * 2 + fullNameHeight
  }

  /// 语音气泡宽度：按 duration 与当前可用宽度钳制
  private func audioWidth() -> CGFloat {
    var audioW = 96.0
    let audioTotalWidth = Double(viewport?.maximumAudioWidth ?? (kScreenWidth <= 325 ? 230 : 265))
    if duration > 2 {
      audioW = min(Double(duration) * 8 + audioW, audioTotalWidth)
    } else {
      audioW = min(audioW, audioTotalWidth)
    }
    return CGFloat(audioW)
  }

  open override func recalculateForViewport() {
    let width = audioWidth()
    guard abs(width - contentSize.width) > 0.5 else { return }
    contentSize = CGSize(width: width, height: contentSize.height)
  }
}
