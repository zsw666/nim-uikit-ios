
// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import UIKit

@objc public protocol EmojiPageViewDataSource: NSObjectProtocol {
  @objc optional func numberOfPages(pageView: EmojiPageView?) -> NSInteger
  @objc optional func pageView(pageView: EmojiPageView?, index: NSInteger) -> UIView
}

@objc public protocol EmojiPageViewDelegate: NSObjectProtocol {
  @objc optional func pageViewScrollEnd(_ pageView: EmojiPageView?,
                                        currentIndex: Int,
                                        totolPages: Int)

  @objc optional func pageViewDidScroll(_ pageView: EmojiPageView?)
  @objc optional func needScrollAnimation() -> Bool
}

open class EmojiPageView: UIView {
  open weak var dataSource: EmojiPageViewDataSource?
  open weak var pageViewDelegate: EmojiPageViewDelegate?
  private var currentPage: NSInteger = 0

  /// 当前页索引：宽度变化重建网格时用于判断是否越界。
  open var currentPageIndex: Int { currentPage }
  private var pages = [AnyObject]()
  private let className = "EmojiPageView"

  override public init(frame: CGRect) {
    super.init(frame: frame)
    setupControls()
  }

  public required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override public var frame: CGRect {
    set {
      let originalWidth = width
      super.frame = newValue
      if originalWidth != frame.size.width {
        reloadData()
      }
    }
    get {
      super.frame
    }
  }

  func setupControls() {
    addSubview(scrollView)
  }

  open func scrollToPage(page: NSInteger) {
    if currentPage != page || page == 0 {
      currentPage = page
      reloadData()
    }
  }

  open func reloadData() {
    calculatePageNumbers()
    setupInit()
//       reloadPage()
  }

  func viewAtIndex(index: NSInteger) -> UIView? {
    if index >= 0, index < pages.count {
      let obj = pages[index]
      if obj.isKind(of: UIView.self) {
        return obj as? UIView
      }
    }
    return nil
  }

  func reloadPage() {
    // reload时候记录上次位置
//        guard let cPage = currentPage else {
//            NELog.errorLog(className, desc: "❌currentPage is nil")
//            return
//        }
    if currentPage >= pages.count {
      currentPage = pages.count - 1
    }
    if currentPage < 0 {
      currentPage = 0
    }
    loadPages(currentPage: currentPage)
    raisePageIndexChangedDelegate()
    setNeedsLayout()
  }

  func calculatePageNumbers() {
    // 重建期间屏蔽滚动回调，避免 contentSize/offset 调整触发 loadPages，
    // 与 setupInit 重复创建同一页视图。
    scrollView.delegate = nil
    for obj in pages {
      if obj.isKind(of: UIView.self) {
        obj.removeFromSuperview()
      }
    }
    // 重建前必须清空旧页槽：否则每次 reload 都会在真实页之后追加一批
    // 空占位页，滚动到这些“幽灵页”时表情区域整页空白。
    pages.removeAll()
    let numberOfPages = dataSource?.numberOfPages?(pageView: self) ?? 0
    // 列宽变化可能让总页数变少；当前页越界时回到最后一页，避免滚动到内容之外。
    if currentPage >= numberOfPages {
      currentPage = max(0, numberOfPages - 1)
    }

    for _ in 0 ..< numberOfPages {
      pages.append(NSNull())
    }
    let size = bounds.size
    scrollView.contentSize = CGSize(
      width: size.width * CGFloat(numberOfPages),
      height: size.height
    )
    // 重建完成后恢复代理，保证用户滑动时能更新 currentPage 并触发
    // loadPages 的按需加载/回收。
    scrollView.delegate = self
  }

  func pageInBound(value: NSInteger, min: NSInteger, max: NSInteger) -> NSInteger {
    var maxUse = max

    if maxUse < min {
      maxUse = min
    }
    var bounded = value
    if bounded > maxUse {
      bounded = maxUse
    }
    if bounded < min {
      bounded = min
    }
    return bounded
  }

  func setupInit() {
    let count = pages.count
    for i in 0 ..< count {
      if let targetView = dataSource?.pageView?(pageView: self, index: i) {
        pages[i] = targetView
        scrollView.addSubview(targetView)
        let size = bounds.size
        targetView.frame = CGRect(
          x: size.width * CGFloat(i),
          y: 0,
          width: size.width,
          height: size.height
        )
      }
    }
  }

  // page载入和销毁
  func loadPages(currentPage: NSInteger?) {
    let count = pages.count
    if count == 0 {
      return
    }
    guard let curPage = currentPage else {
      return
    }

    let first = pageInBound(value: curPage - 1, min: 0, max: count - 1)
    let last = pageInBound(value: curPage + 1, min: 0, max: count - 1)
    let range = NSRange(location: first, length: last - first + 1)
    for i in 0 ..< count {
      if NSLocationInRange(i, range) {
        let obj = pages[i]
        if !obj.isKind(of: UIView.self) {
          if let targetView = dataSource?.pageView?(pageView: self, index: i) {
            pages[i] = targetView
            scrollView.addSubview(targetView)
            let size = bounds.size
            targetView.frame = CGRect(
              x: size.width * CGFloat(i),
              y: 0,
              width: size.width,
              height: size.height
            )
          } else {
            assertionFailure()
          }
        }
      } else {
        let obj = pages[i]
        if obj.isKind(of: UIView.self) {
          obj.removeFromSuperview()
          pages[i] = NSNull()
        }
      }
    }
  }

  override open func layoutSubviews() {
    super.layoutSubviews()
    let size = bounds.size
    scrollView.contentSize = CGSize(
      width: size.width * CGFloat(pages.count),
      height: size.height
    )

    for i in 0 ..< pages.count {
      let obj = pages[i]
      if obj.isKind(of: UIView.self) {
        (obj as! UIView).frame = CGRect(
          x: size.width * CGFloat(i),
          y: 0,
          width: size.width,
          height: size.height
        )
      }
    }

//        for obj in pages {
//            if obj.isKind(of: UIView.self) {
//              (obj as! UIView).frame = CGRect.init(x: size.width, y: 0, width: size.width, height:
//              size.height)
//            }
//        }
    let animation = pageViewDelegate?.needScrollAnimation?()
//        if let current = currentPage {
    scrollView.scrollRectToVisible(
      CGRect(x: CGFloat(currentPage) * size.width, y: 0, width: size.width,
             height: size.height),
      animated: animation ?? false
    )
//        }
  }

  // MARK: private method

  private lazy var scrollView: UIScrollView = {
    let scrollView = UIScrollView(frame: self.bounds)
    scrollView.autoresizingMask = .flexibleWidth
    scrollView.showsVerticalScrollIndicator = false
    scrollView.showsHorizontalScrollIndicator = false
    scrollView.isPagingEnabled = true
    scrollView.delegate = self
    scrollView.scrollsToTop = false
    return scrollView
  }()

  // MARK: 辅助方法

  func raisePageIndexChangedDelegate() {
    pageViewDelegate?.pageViewScrollEnd?(
      self,
      currentIndex: currentPage,
      totolPages: pages.count
    )
  }
}

extension EmojiPageView: UIScrollViewDelegate {
  public func scrollViewDidScroll(_ scrollView: UIScrollView) {
    let width = scrollView.bounds.size.width
    guard width > 0 else { return }
    let offsetX = scrollView.contentOffset.x
    let page = Int(abs(offsetX / width))
    if page >= 0, page < pages.count {
      if currentPage == page {
        return
      }
      currentPage = page
      loadPages(currentPage: currentPage)
    }

    pageViewDelegate?.pageViewDidScroll?(self)
  }

  public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
    pageViewDelegate?.pageViewScrollEnd?(
      self,
      currentIndex: currentPage,
      totolPages: pages.count
    )
  }
}
