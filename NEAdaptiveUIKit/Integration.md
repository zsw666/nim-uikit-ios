# 客户接入与验证

`NEAdaptiveUIKit` 只依赖 UIKit。客户提供现有消息、联系人、我的三个导航栈及详情导航栈；组件负责栏宽、rail、导航呈现，不接管 SDK、会话订阅或 ViewModel。

## 启动门禁与普通设备兼容

自适应外壳是 Duo 专用的可选呈现路径。宿主必须在首次创建根页面时先完成设备判断，再选择唯一的容器。

`NEAdaptiveDeviceGate.isFoldableDevice` 的几何判定只认可「侧边控件区」：横向安全区仅在单侧存在（Duo 右侧 84pt），且存在贴左右边缘的竖向窄条遮挡区（Duo 实测 84x124）。普通 iPhone 的刘海、灵动岛、状态栏同为 `reservedRegions(kind: .occlusion)`，但都是横向条；横屏刘海机型的左右安全区对称，因此都不会命中。不要把「遮挡区非空」当作折叠屏证据，否则 iOS 27.1 上的普通 iPhone 会误入双栏外壳。

```swift
let useAdaptiveUIKit = NEAdaptiveDeviceGate.isFoldableDevice
  && !UserDefaults.standard.bool(forKey: "disableAdaptiveUIKit")
let root: UIViewController
if useAdaptiveUIKit {
  root = makeAdaptiveShell()
} else {
  root = makeLegacyTabBarController()
}
window.rootViewController = root
```

Demo 的 `NEAdaptiveDeviceGate` 使用已验证的 Duo 真机/模拟器标识；普通 iPhone、iPad 和普通模拟器必须走 legacy 分支。普通分支不能创建 adaptive shell、rail 或 Duo 专用导航处理器，也不能执行详情 viewport、键盘/菜单/录音边界和列表重算的 Duo 分支。门禁要在启动根组装时生效，不能等点击通讯录、我的或会话后再切换容器。公共策略层本身继续只消费窗口几何；这保证已启用的 Duo 外壳可以响应折叠、展开、旋转和窗口变化，同时不改变非折叠设备原有的 tab、导航、尺寸计算、业务路由和生命周期。

## 安装

本地源码 CocoaPods：

```ruby
pod 'NEAdaptiveUIKit', :path => '../NEAdaptiveUIKit'
```

纯呈现组件也提供 Swift Package，最低 iOS 15。聊天组件当前采用 CocoaPods 依赖链；接入时同时更新 NEChatUIKit 和 NEAdaptiveUIKit。发布 Podspec 的配置路径需按目标源码仓库布局合并，参见 source-sync 清单。

## 接入已有导航

```swift
import NEAdaptiveUIKit

let dimensions = NEAdaptiveShellConfiguration(
  railWidth: 72, singleContentMinimumWidth: 240,
  masterMinimumWidth: 240, detailMinimumWidth: 320,
  dividerWidth: 1, mediumMasterWidth: 280,
  expandedMasterWidth: 320, masterMaximumWidth: 360
)
dimensions.railUsesTrailingEdge = true
dimensions.railItemHeight = 64
dimensions.railItemSpacing = 18
// 分区入口组固定在侧栏底部（产品稿）；railItemsTopInset 已废弃，不再读取。
dimensions.railItemsBottomInset = 12
dimensions.railBackTopInset = 168
// 返回 / 右侧操作统一圆形控件的尺寸与外观；颜色由当前皮肤提供，下面是 Normal 皮肤的示例值。
dimensions.railBackButtonSize = 44
dimensions.railActionButtonSize = 52
dimensions.railControlBackgroundColor = .white
dimensions.railControlBorderColor = UIColor(red: 0.91, green: 0.92, blue: 0.93, alpha: 1)
dimensions.railActionTextColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)
dimensions.railActionTextFont = .systemFont(ofSize: 14, weight: .medium)
// 数量角标：默认跟随 selectedTintColor（飞书/NormalUI #337EFF，微信/FunUI #58BE6B）；
// 如需固定色再显式覆盖以下两行。
dimensions.railBadgeBackgroundColor = nil
dimensions.railBadgeTextColor = .white
let shell = NEAdaptiveShellViewController(
  sections: [messagesNavigation, contactsNavigation, mineNavigation],
  detailNavigationController: chatNavigation,
  configuration: dimensions
)
shell.conversationCoordinator.controllerFactory = { intent in
  // 复用现有初始化入口，保留原路由参数；不在这里查询、修改 SDK 状态。
  existingChatFactory(intent.route, intent.parameters)
}
window.rootViewController = shell
```

示例数值是可配置研发参数，接入方应以窗口 UIKit points 校准。Duo 校准值将 rail 放在窗口 physical trailing edge（包含右侧系统状态区的横向安全区），因此内容宽度按窗口左侧安全区到 rail 起点计算。稿件状态投影为：D-L 和双屏显示消息、通讯录、我的三个入口，入口组固定在侧栏底部；D-C 只显示 rail 顶部返回箭头，三个入口隐藏。非 Duo 接入可保持 `railUsesTrailingEdge = false` 并自行校准节奏值。三个 section 的 `tabBarItem` 提供当前皮肤图标、标题和 badge，更新 badge 后调用 `updateRailItems()`。原 unread 订阅所有者继续负责订阅及释放。D-C 返回入口默认使用系统返回样式（`chevron.left`），与右侧系统状态区（时钟 / Wi-Fi）同轴；如需沿用皮肤自绘返回图，关闭 `configuration.usesSystemBackButtonStyle` 并设置 `backImage`。backAccessibilityLabel 由当前皮肤提供。

## 侧栏导航迁移

紧邻侧栏的承载页（Medium/Expanded 的右列页、Compact 的单内容页）会把页面导航栏的返回与右侧按钮迁移到 rail：返回在上、右侧操作依次在下，页面自己的入口隐藏；左列根列表和空占位保持原样。迁移是呈现层行为，宿主不需要逐页接线：

- 自绘标题栏按 `id.backArrow` / `id.threePoint` 识别，支持 `NENavigationView` 及其子类（如 `ChatNavigationView`）；系统导航使用 `navigationItem.leftBarButtonItem` / `rightBarButtonItems`。
- 页面自绘头部（非 `NENavigationView`）的接入约定：返回使用 `NEUnifiedBackButton`（与导航栏同源），兼容 `id.arrowDown`；右侧操作使用 `id.sureButton` / `id.multiSelect` / `id.adaptiveAction`，并与返回入口同处头部行。
- 列内 `.overCurrentContext` present 页面同样进入承载链：顶层页面入口迁移到侧栏，底层页面入口保持隐藏。`.pageSheet` / `.custom` / `.fullScreen` 等遮挡型呈现不改变侧栏状态（侧栏保留 presenter 页面入口，被系统遮罩覆盖），关闭后自然保持；`UIAlertController` 不参与列内链，避免系统弹层关闭后返回丢失。
- 列内 `.overCurrentContext` 弹层自身没有可迁移入口时（如底部操作弹窗），侧栏会随顶层隐藏并需要关闭后恢复：弹层必须在 `viewWillAppear` / `viewDidDisappear` 发布 `NENotificationName.adaptivePresentationDidChange`（`NECustomActionSheetController`、语言面板、分组名称弹层、文本详情已接入）。
- 侧栏通过 `alpha = 0` 隐藏页面原入口（不改变页面自身的 `isHidden` 语义），自绘头部可据此调整相邻间距。页面不要改写被侧栏接管入口的 `alpha`；可用/禁用请使用 `isEnabled`，否则会把入口重新露出来（群成员选择页的加载刷新已按此约定修正）。Fun 会话搜索 / Fun 聊天记录搜索在侧栏承载（或页面自身隐藏返回入口）时把搜索框左间距从 58 收回到 12。
- 兜底返回：页面没有任何可解析的标题栏/返回按钮、但导航栈深 > 1 时，侧栏补一个返回并执行 pop，避免 headerless 页面（如演示工程的地图占位页）无法返回。
- 右侧操作保留页面原文案；`确定(10)` 这类尾部计数在视觉上拆为角标，无障碍标签仍读原完整文案。
- 点击侧栏按钮调用页面原按钮登记的 selector 目标，页面自己的“取消”“返回”语义（清理未读、二次确认）继续生效。
- 页面改文案或启用态后：使用 `NENavigationView` 的页面调用 `navigationView.notifyActionsChanged()`（IMUIKit 内置选择页、群成员选择页已接入）；自定义标题栏实现可直接调用 `shell.refreshRailNavigation()`。启用态/显隐由外壳观察并自动同步。
- 页面转场在 `willShow` 阶段提前压制原入口，不会先展示后隐藏；页面切换自绘/系统导航时自动重建绑定。
- 页面离开侧栏承载、切回旧版布局或调用 `detachSectionsForLegacyTransfer()` 时，原入口自动归还。
- 自绘标题栏且不使用 `NENavigationView` 的客户页面目前只迁移返回（外壳兜底），右侧操作保留在页面内；如需完整迁移，建议改用 `NENavigationView` 或系统导航项。


宿主创建根控制器时即组装 shell 和根导航呈现接线，不等待 viewDidAppear 或用户点击；窗口可用后的首次布局按实际 point 几何确定 Profile。Medium/Expanded 的通讯录、我的从首次显示开始保持左侧根页面与右侧空详情；无需先点击子页面触发分栏。返回根页面时清空右侧详情，双栏仍保留。空详情使用宿主当前皮肤的既有空态组件和资源。

通讯录、我的的根导航在执行原 push 前调用公开入口：

```swift
if !shell.presentSectionChild(child, from: sectionNavigation, animated: true) {
  sectionNavigation.pushViewController(child, animated: true)
}
```

返回 true 表示页面已在右侧详情呈现，调用方不再 push；Compact 或旧布局返回 false，继续原导航行为。详情中的更深层页面沿用自己的导航栈。Demo 通过 `NEAdaptiveDemoNavigationController` 在根导航 push 前接入同一入口；普通导航的 `didShow` 观察仅用于兼容未接入此入口的客户，不能作为 Demo 点击后才调整栏数的主路径。

已有会话点击处理完提醒清理、机器人分流后，在最终呈现点调用 `openConversation(_:)`；返回 false 时只执行原 Router 一次。Swift 客户可使用 `ChatRouter.setConversationPresentationHandler(_:for:)` 为原导航栈绑定最终呈现闭包，闭包弱引用 shell，拆卸时传 nil 解绑。自定义路由应使用自己的 factory，不能绕过已有 override。Objective-C 可直接使用公开 shell、configuration、intent、coordinator；自行在最终路由点调用 shell 的 `openConversation:`。

Demo 将列表点击交给实际注册的 Router，只有默认聊天 handler 在执行后选择自适应呈现。客户替换同一路由 handler 后仍直接执行客户逻辑，不会先由 Demo 的标准 controller factory 截走。需要让自定义页面进入 detail 的客户，应在自己的 handler 最终呈现点明确调用 shell 并提供对应 factory；不应在列表的 `onOpenConversation` 前置 hook 中无条件调用标准 factory。该 hook 是客户可选接口，Demo 不安装也不清空客户绑定。

同一 intent key 普通重复点击不重建页面，扩展页重选返回 root。D-C 从聊天返回列表会关闭当前会话并让右列回到空占位；再次打开会话会重新创建聊天页。包含 anchor/恢复动作的意图设 `requiresPresentationAction`，并提供 `presentationAction` 在保留 root 上执行原定位方法；处理失败返回 false。不同会话使用不同 key。bot 的 session/topic 必须纳入 key。

根容器自动采集 window、safe area、trait 和尺寸变化；SceneDelegate 更新可调用 `refreshWindow()`。解除竖屏限制须同时配置 Info.plist、AppDelegate 和宿主导航方向。布局模式依据可用宽度，不能把设计像素或设备型号作为折叠 API。

## 回滚及兼容

未创建 shell 时沿用原 tab 和 Router。绑定闭包缺失或拒绝处理时沿用原 route。Demo 的 `disableAdaptiveUIKit` UserDefaults 为兼容验证入口，在创建根页面前生效。切换前解绑原导航栈，保留原订阅拥有者，不能同时创建两组业务监听。

## 验证

- 公共包：`swift test`；UIKit 生命周期与协调器测试需通过 iOS simulator XCTest 执行。
- App：Normal/Fun、云端/本地分别运行；检查外屏列表/聊天、展开双栏、横屏、rail 返回、会话重复点击和扩展页返回。
- 保持：草稿、回复、多选、当前阅读消息位置、输入/表情页、历史定位；尺寸变化不触发业务重新加载。
- 键盘：检查所属窗口与详情区域实际交集；菜单不得越过详情边界。Fun 录音按原发送/取消规则验证。
- 客户自定义 controller/路由必须独立验收。构建或纯策略测试通过不能替代上述运行验证。

呼叫组件 4.8.8 已提供 arm64 Simulator 切片，Duo 模拟器无需再关闭呼叫依赖或使用额外的 CallKit 条件编译。本 Demo 明确不集成地图组件，位置消息路由保留无地图 fallback；如需恢复地图能力，应作为独立依赖变更重新评估 Simulator slice 和运行时验收。

右栏返回按钮的纵坐标由 `railBackTopInset` 注入，与内容区 top safe area 分开；Demo 的 168 points 为按稿件的接入校准值，位于右侧系统状态区域下方。客户应按所属窗口的实际状态区域校准，组件不伪画或推测系统状态区。

返回入口只保留一份：Compact 聊天根由右 rail 返回列表；聊天扩展页、通讯录和我的子页面沿用各自导航栏返回。Compact 聊天扩展页同时隐藏 rail 返回与三个 section 入口；双栏聊天根不额外提供关闭详情按钮，页面自身有返回按钮时由 rail 按原语义展示，外壳不隐藏也不补返回。宿主需给右列导航提供空详情作为根：聊天、会话一级页面（搜索/加好友）及迁移的分区子页面压在其上，页面自身返回按钮因此存在；不要在宿主导航里按栈索引隐藏/强制显示页面返回。

Compact 通讯录/我的子页面隐藏右侧三个 section 入口，保留原导航栏返回；返回根页面恢复入口。Medium/Expanded 继续保留右侧 section 导航。

根列表选中背景：高亮只能有一个权威来源——`onDetailPlaceholderChanged`。外壳在每次布局把「并排双栏下右列是否有内容」幂等同步给宿主；部署在 `onContentLayout` 或页面内部再写 `listSelectionBackgroundColor` 会与本回调相互覆盖，导致占位时高亮残留或打开子页后高亮丢失。Demo 在回调中统一设置/清除三个分区根页面的 `listSelectionBackgroundColor`（取当前皮肤 `selectedTintColor.withAlphaComponent(0.1)`），关闭时同时递归 `deselectRow`；折叠或降级为单栏时外壳固定上报占位。根列表在点击时记录会话 ID、联系人账号/特殊入口路由或「我的」行号；选中色重新启用时按最新数据无动画、无滚动地 `selectRow` 恢复，不再次执行点击回调或路由。此 hook 只处理视觉，不改变数据、点击回调或路由。

表格行内容边界：shell 已处理横向安全区预算，Demo 通过 `ne_setContentInsetsManagedByContainer(true)` 避免表格再次缩窄 cell。恢复旧容器时调用 false，恢复每个 table 原设置。

## 几何与窗口权威源（2026-10）

- 页面尺寸来源为当前 scene / window / view bounds；`NEConstant.screenWidth/screenHeight` 仅作为尚未迁移调用的动态兜底，scene 不可用时才回退 `UIScreen`，不再缓存首屏尺寸。
- `NEWindowSnapshot` 包含 `displayScale` 与当前激活的 occlusion/division 占位区；只用于判断是否需要刷新，不直接参与页面或 rail 布局。
- 宿主在首次组装根页面前设置 `NEAdaptiveDeviceGate.isAdaptiveHostActive`。页面不再读取机型/设备标识决定尺寸；未显式设置的宿主回退到原门禁，保持旧行为。
- 多 scene：窗口、弹层、Toast、录音浮层从当前 controller 的 `view.window` 或活跃 scene 获取，不使用应用级 `keyWindow` 或固定 `UIScreen` 作为页面尺寸。
- 非 Duo/legacy：单 scene 下 scene/window/UIScreen 相同，动态值与旧常量逐项一致；不得引入 rail 或双栏。
- 仍需人工验收：文本长按菜单、表情面板贴边、Fun 录音浮层、PhotoBrowser 分页、AI 划词搜弹窗（展开双栏限定右列仍未实现）。

## 折叠态重排与真机诊断（2026-11）

- 过渡收尾必须重排：外壳在 `viewSafeAreaInsetsDidChange` 里显式 `layoutContent()`（只刷新窗口快照会被去重吞掉），`viewWillTransition` 的 completion 用最终几何再排一次。缺少这一步时，真机上"展开 → 折叠"会把过渡态几何固化到内容列，表现为整列右移、左侧留白、表格缩进。
- 折叠瞬间的表格重载（`reloadTablesAndResetOffset` + 抖动 + `CATransaction.flush()`）在转场动画期间推迟到动画结束执行；动画中间宽度不再参与行高/偏移计算。
- 布局自检：每次布局后 0.35s 比对"上次布局几何"与"当前几何"，不一致立即重排并记录 `audit STALE/OK`；最多连续修复 4 次后记录 `GIVE-UP`。正常路径结果不变。
- 姿态变化后宿主应重置表格/滚动视图的"托管 inset"快照：`ne_resetContentInsetsManagedByContainer()` / `ne_resetScrollIndicatorsManagedByContainer()`，下一次 `prepareAdaptivePage` 会按当前安全区重新采集。示例在 `onGeometryChanged` 与 `scene(_:didUpdate:)` 中调用。
- 真机诊断：`NEAdaptiveDiagnostics.shared.enable()`（默认关闭，只依赖 Foundation/UIKit）后同时写控制台与 `Documents/NEAdaptive.log`；`dumpEnvironment(_:)` 输出 `UIScreen`、每个 scene 的 bounds、每个 window 的 frame/safeArea、`reservedRegions`、`statusBarFrame`。外壳提供 `refreshLayout()` 与 `dumpDiagnostics(_:)`。示例工程启动即开启，三指长按 1.2s 导出。
- 登录窗口（YXLogin）：窗口优先挂到当前活跃 `UIWindowScene`，登录内容列限制最大宽度 480pt 并居中；折叠屏/宽窗口下返回键移到右上圆形，并按安全区/系统占位动态计算位置。复用覆盖窗前先隐藏旧窗口，`resignKeyWindowNav` 后显式隐藏，避免出现「页面可见但点不动」。

## 接入 IMUIKit v9（9.8.0）

1. Podfile 指向本仓库路径并加入 `NEAdaptiveUIKit`：

```ruby
pod 'NEAdaptiveUIKit', :path => '../NEAdaptiveUIKit/NEAdaptiveUIKit.podspec'
```

2. 装配外壳（替换原 `NETabBarController`）：

```swift
let shell = NEAdaptiveShellViewController(
  sections: [messagesNav, contactsNav, meNav],
  detailNavigationController: detailNav,
  configuration: NEAdaptiveShellConfiguration(railWidth: 72, /* ... */)
)
window.rootViewController = shell
```

3. 注册 3 个行为钩子：

| 钩子 | 作用 |
| --- | --- |
| `shell.conversationCoordinator.controllerFactory` | 按 intent 创建聊天页 |
| `NEBaseConversationController.onOpenConversation` | 列表点击交给 `shell.openConversation`，返回 true 跳过原路由 |
| `NENavigationController.pushInterceptor` | 通讯录/我的一级页面交给 `shell.presentSectionChild` |

4. 弹层（可选）：设置 `NEColumnPresentation.containerProvider` 返回详情列容器，
   详情列内的 `NEAdaptiveBottomSheetController` 子类会自动列内承载。

5. 几何与 viewport：`NEConstant.screenWidth` 等按 `UIWindowScene` 计算；
   聊天页通过 `NEChatViewport` 与 `NEChatViewportAware` 在列宽变化时重算模型与 cell 尺寸。
