# NEAdaptiveUIKit

Swift UIKit 的可选自适应呈现组件，最低 iOS 15。支持 Compact 单内容页、Medium/Expanded 各 section 的双栏和唯一右侧 navigation rail，窗口变化时复用已有 section 导航栈及聊天实例。核心只依赖 Foundation/UIKit，不依赖 NIM SDK、NEChatKit、登录或呼叫组件；不会订阅未读、修改 ViewModel、消息数据或业务路由参数。

窗口原始 point bounds 用于 Profile 初筛；系统 safe area 和 rail 用于内容预算。键盘不参与 Profile。栏宽参数由接入方显式提供，尚未提供经 Duo 校准的发布默认值。策略返回区域宽度及降级原因，不生成或管理 UIView。

## 宿主启用范围

`NEAdaptiveUIKit` 的几何策略在被宿主组装后仍只根据当前窗口的 point 几何、安全区和 trait 解析 Profile；设备门禁属于宿主启动层，不属于几何策略。Demo 在创建根控制器时使用 `NEAdaptiveDeviceGate.isFoldableDevice`，仅在当前 Duo 设备上创建 adaptive shell。普通 iPhone、iPad 及普通模拟器直接创建原有 `UITabBarController`/`NENavigationController`，不创建 shell、不安装 rail 或 section child handler，也不调用 Duo 专用 viewport、键盘、菜单和尺寸重算分支。

门禁必须在首次根页面组装前完成，而不是在用户点击通讯录、我的或会话后再切换容器。关闭 `disableAdaptiveUIKit` 或设备未通过门禁时，宿主应完整沿用原 tab、导航栈、路由和屏幕尺寸计算；该路径的显示逻辑和生命周期保持 legacy 行为。接入其他折叠设备时，由宿主提供经过验证的设备策略并保持同样的“启动前选择、普通设备 legacy”契约。

`NEAdaptiveWindowContext` 在主线程使用：创建后调用 `refresh()` 首次采集；宿主后续从场景更新、根容器转场完成、safe area/trait 变化入口调用同一方法。UIKit 初始化器只弱引用明确传入的 UIWindow，读取窗口而非根页面的 safe area。相同快照不回调，回调中再次刷新会在当前回调结束后采样；解绑时调用 `invalidate()` 清除快照和闭包，此实例不再恢复。回调应弱引用宿主，避免宿主持有 context 时形成闭包循环。窗口释放后，下次 refresh 清除快照；不承诺窗口 deinit 时主动通知。

公开能力：

- `NEAdaptiveLayoutPolicy` / `NEAdaptiveWindowContext`：显式尺寸配置、point 几何、安全区预算与窗口快照；shell 自动接线 root/safe-area/trait 更新。
- `NEAdaptiveShellConfiguration`：除栏宽外还提供侧栏控件外观（`railBackButtonSize`、`railActionButtonSize`、`railControlBackgroundColor`、`railControlBorderColor`、`railActionTextFont`、`railBadgeBackgroundColor`，nil 时跟随 `selectedTintColor`：飞书/NormalUI #337EFF，微信/FunUI #58BE6B）与底部入口组间距（`railItemsBottomInset`）；`railItemsTopInset` 已废弃。侧栏按钮由页面导航栏解析得到，宿主无需逐页接线；页面改导航栏文案后调用 `NENavigationView.notifyActionsChanged()`（NECommonUIKit 自绘标题栏）或 `refreshRailNavigation()`，侧栏会做一次轻量重排。

- `NEAdaptiveShellViewController`：既有导航栈与稳定的直接双栏 host。Duo 始终由 shell 自己持有唯一 trailing rail；不使用系统 `tabSidebar`，因为系统栏边缘和重叠策略不能作为产品稿件的右侧布局保证。接入方将 `railUsesTrailingEdge` 设为 `true` 时，rail 覆盖窗口 physical trailing edge，并将右侧横向安全区纳入 rail；D-L/双屏显示三个入口，D-C 只显示顶部返回箭头。角标来自提供的 `UITabBarItem`；客户继续持有原订阅所有者。
- `presentSectionChild(_:from:animated:) -> Bool`：通讯录/我的根导航 push 前的公开呈现入口；Medium/Expanded 将子页面直接呈现在右栏，Compact 返回 false，由调用方继续原 push。普通导航 `didShow` 仅兼容尚未接入该入口的宿主。
- 侧栏导航动作（最新 UI 稿）：紧邻侧栏的承载页把返回入口与右侧操作迁移到 rail——返回在上、右侧操作在下、消息/通讯录/我的入口组固定在侧栏底部。返回统一为圆形按钮（`chevron.left` 或皮肤返回图）；右侧操作保留原文案，`确定(10)` 这类尾部计数拆成角标。页面原入口按透明度隐藏（自绘 `NENavigationView`）或移出 `UINavigationItem`（系统导航），离开承载或回退旧版布局时归还。点击侧栏按钮转发页面原按钮的 selector 目标，业务回调、动态文案和数量仍由页面持有。左列根列表与空占位不迁移，保持自己的标题栏。
- 列内 present：右列（折叠态唯一内容页）通过 `.overCurrentContext` 呈现的页面也会进入承载链，顶层页面的入口迁移到侧栏，底层页面入口保持隐藏；pageSheet/全屏/custom 等遮挡型呈现不改变侧栏状态（侧栏保留 presenter 页面入口，被系统遮罩覆盖），关闭后无需刷新即可保持。
- 自绘标题栏接入：返回入口使用 `NEUnifiedBackButton`（与导航栏同源），或 `id.arrowDown` 收起入口；右侧操作使用 `id.sureButton` / `id.multiSelect` / `id.adaptiveAction`，且与返回入口同处头部行。页面出现/消失时发布 `NENotificationName.adaptivePresentationDidChange`（字符串与 `NEAdaptivePresentationDidChange` 一致），侧栏会立刻重解析；无 NECommonUIKit 的宿主可直接调用 `refreshRailNavigation()`。

- `NEChatDetailHostController`：保持聊天导航栈父容器，纯窗口重排不触发聊天假离场。
- `NEConversationOpenIntent` / `NEConversationNavigationCoordinator`：中立身份、原路由参数、重复打开 no-op、扩展返回根、位置/恢复动作作用于保留 root；拒绝时调用方继续旧路由一次。

UIKit 类型、intent、configuration、handler、coordinator 对 Objective-C 可见；纯几何值类型供 Swift 使用。尺寸由宿主显式注入，示例数值不是设备默认值。D-C 返回位于右 rail 顶部、与系统状态区（时钟 / Wi-Fi）同轴，默认使用系统返回按钮样式（SF Symbol `chevron.left`）；接入方可关闭 `usesSystemBackButtonStyle` 以沿用皮肤 `backImage`。D-C 返回列表后右列回到空占位；再次打开会话会重新创建聊天页，与普通导航返回一致。无障碍文案、rail 主题由当前皮肤提供；D-S 页面自身提供返回入口时由 rail 展示，外壳不额外隐藏或补返回。展开态右列保留空详情作为导航栈底，聊天和会话一级页面（顶部搜索、加好友等）按普通栈中页压在其上，因此页面自身的返回按钮存在并按页面语义展示；宿主不要按栈索引隐藏/强制显示页面返回。

启动首次窗口布局即确定 Profile；Medium/Expanded 中通讯录/我的保持左侧根页面与右侧空详情，打开子页面只更新右栏，返回根页面后保留双栏。窗口变窄时回收为原导航栈，重新展开时恢复左右容器。空详情由宿主提供当前皮肤的既有空态。

参见 [Integration.md](Integration.md) 的完整接线与回滚要求。客户首次组装前将 section 从旧 parent 脱离；退出时解绑处理器、调用 `invalidateWindowContext()`。极窄窗口由外壳自动投影为全宽单页与底部导航，保留聊天和导航控制器的父容器。`onLegacyFallback` 在每次进入回退状态时通知宿主；宿主可恢复原导航，但存在活动聊天时应保持稳定容器，避免触发生命周期退出。

源码安装：本地 CocoaPods `pod 'NEAdaptiveUIKit', :path => '../NEAdaptiveUIKit'`；或本目录作为 Swift Package。Pod 同时支持本地模块与开源仓库模块路径。二进制构建方式见 [Release.md](Release.md)，当前尚无默认在线制品 URL。

验证：本目录运行 `swift test`；iOS 模拟器运行 `xcodebuild -scheme NEAdaptiveUIKit -destination 'platform=iOS Simulator,id=<UDID>' test CODE_SIGNING_ALLOWED=NO`，包含 UIKit 生命周期/协调器及独立客户宿主测试。`bash CustomerHost/verify-public-api.sh` 编译真实 Swift 导出头的独立 Objective-C 样例，无 SDK 依赖。人工 resize 验证容器契约；实际外屏/内屏、横屏、两皮肤、输入/消息状态仍需宿主运行验收。

几何来源（2026-10）：页面使用当前 scene/window/view 的 bounds；共享常量与快照只用于未迁移调用和刷新判定，不在页面层读取机型。宿主需在组装根页面前设置 `NEAdaptiveDeviceGate.isAdaptiveHostActive`；未设置时回退原门禁。非 Duo/legacy 路径保持原有 tab/导航与尺寸，不创建 rail 或双栏。

