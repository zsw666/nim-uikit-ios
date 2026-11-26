# NEAdaptiveUIKit Changelog

## 9.8.0(2026-11-26)
### New Features
* 新增独立 pod `NEAdaptiveUIKit`（Swift-only、iOS 15、NIMSDK 9.21.18）：按 `UIWindowScene` 几何驱动外壳，支持 Duo 三姿态（Closed / Partially Open / Open），展开态左列表 + 右详情 + 右侧 rail。
* 提供 `NEAdaptiveShellViewController`、`NEChatDetailHostController`、`NEConversationNavigationCoordinator`、`NEConversationOpenIntent` 等公开接线能力，窗口变化时复用已有导航栈与聊天实例。
* v9 侧接线点：`NEConstant` 几何按窗口场景计算、`NEChatViewport` 模型级尺寸重算、`NEBaseConversationController.onOpenConversation`（列表点击进右栏）、`NEColumnPresentation.mountIfPossible`（详情列内弹层）、`NEUnifiedBackButton`（统一返回入口）；Demo 侧另有 `NENavigationController.pushInterceptor` 把通讯录/我的一级页面放进右栏。
* rail 支持未读红点并保持状态（切换分区/重排后不闪烁）；配置项 `railBackButtonSize`、`railActionButtonSize`、`railControlBackgroundColor/BorderColor`、`railActionTextColor/Font`、`railBadgeBackgroundColor/TextColor`、`railItemsBottomInset`，`railItemsTopInset` 废弃。
* 新增 `NEAdaptiveDiagnostics`（`enable()`、`dumpEnvironment(_:)`，默认关闭，可写 `Documents/NEAdaptive.log`）与外壳 `refreshLayout()`、`dumpDiagnostics(_:)`，便于真机排查折叠/转场布局。
### Bug Fixes
* 修复 Duo 真机「展开 → 折叠」后内容列整体右移/左侧留白/表格缩进：`viewSafeAreaInsetsDidChange` 与 `viewWillTransition` 收尾都按最终几何重排，折叠瞬间的表格重载推迟到转场结束。
* 新增布局自检（0.35s 后比对几何，`STALE` 立即重排并记录 `audit`），异常姿态可自恢复。
* `onGeometryChanged` 负载补充 `contentHostX/Y`、四边安全区、`section`、`paired`、`legacy`、`transitioning`，宿主可在姿态变化后重置页面 inset。
* 修复 rail 返回键在空占位/折叠残留场景误显示；折叠→展开后详情列不再残留系统导航栏返回按钮，返回统一由 rail 承担。
* 修复消息/通讯录 rail 红点在分区切换时被重置/闪烁。
### 已知限制
* 详情列内的 `UIAlertController`（拍照/相册）仍是系统 modal，未改为列内承载。
* 自动化：`IMUIKitExampleTest` 中自适应与回归用例全部通过；UI 用例依赖 clone 登录态，无登录时 skip。

## 10.9.75(2026-11-03)
### Geometry
* `NEWindowSnapshot` 增加 `displayScale` 与 active occlusion/division 占位区；相等性包含占位区变化，刷新只触发一次。
* 窗口/弹层/Toast/录音浮层改为当前 scene 或 controller 窗口；`NEAlertViewController` 使用 `UIWindow(windowScene:)` 并恢复宿主窗口。
* 共享屏幕常量改为按当前 scene 动态计算；新增 `NEAdaptiveDeviceGate.isAdaptiveHostActive` 宿主能力标记，页面不再按机型决定尺寸。
* 聊天核心、列表衍生页、AI 搜索、overlay/scale 清理 `UIScreen.main` 依赖；非折叠屏值与旧常量一致。
### New Features
* 侧栏导航按最新 UI 稿重排：返回入口在上、页面右侧操作在下、消息/通讯录/我的入口组固定在侧栏底部（不再居中）。
* 返回与右侧操作统一为圆形控件（浅色底 + 细描边）；右侧操作保留页面原文案，`确定(10)` 类尾部计数拆为角标。
* 页面导航栏的返回与右侧按钮在 Duo 下迁移到侧栏：点击转发页面原按钮的 selector 目标，离开承载、切回旧版布局或 `detachSectionsForLegacyTransfer()` 时自动归还。
* 新增 `railBackButtonSize`、`railActionButtonSize`、`railControlBackgroundColor`、`railControlBorderColor`、`railActionTextColor`、`railActionTextFont`、`railBadgeBackgroundColor`、`railBadgeTextColor`、`railItemsBottomInset` 配置；`railItemsTopInset` 废弃。
* 新增 `refreshRailNavigation()`，供自定义导航栏在文案/启用态变化后主动刷新侧栏。

### New Features（侧栏迁移补充）
* 列内 present 页面纳入侧栏承载链：@人员选择、转发选择、转发已选等 `.overCurrentContext` 页面出现在右列时，顶层返回/右侧操作迁移到侧栏，底层页面入口保持隐藏。
* 支持自绘标题栏：识别 `NEUnifiedBackButton`（按类名）与 `id.arrowDown` 收起入口，右侧操作支持 `id.sureButton` / `id.multiSelect` / `id.adaptiveAction`。
* 新增 `NENotificationName.adaptivePresentationDidChange`；列内 present 页面在出现/消失时通知侧栏重解析。pageSheet / 全屏 / custom 等遮挡型呈现不再改写侧栏状态（侧栏保留 presenter 页面入口，被系统遮罩覆盖）；UIAlertController 不参与列内链，避免关闭后返回入口丢失。
* Fun 会话搜索 / Fun 聊天记录搜索：侧栏承载时把搜索框左间距从 58 收回到 12，不再留下被侧栏接管的返回按钮空位；非侧栏承载时保持 58。
* 修复无标题栏的 push 页面（如演示工程地图占位页）在侧栏没有返回入口：页面没有可解析的返回按钮时，只要导航栈深 > 1，侧栏补一个返回并执行 pop。
* 单选群成员选择页（如聊天记录「按群成员搜索」，`selectCountLimit == 1`）不再展示「确定(1)」计数，侧栏「确定」也不再带数量角标；多选场景保持原计数。
* 修复群成员选择页成员异步加载完成后把右侧「确定」的 `alpha` 重置为 1，导致页面内与侧栏同时出现「确定」：加载刷新不再覆盖侧栏的隐藏状态。
* 修复文件搜索结果页「更多」底部弹窗取消后侧栏返回消失：`NECustomActionSheetController` 在出现/消失时发布通知，侧栏恢复承载页入口；Fun 其他使用该弹窗的页面（图片/视频选择、转发、Pin/收藏操作、通话操作等）一并修复。
* 修复展开态进入群/单聊设置及多级子页面后折叠，侧栏返回直接回到会话列表：D-C 返回列表只作用于聊天根页，聊天栈上方的页面逐级 pop。
* 移除「展开态聊天根不展示返回」的旧约束：页面自身有返回按钮时由侧栏展示，外壳不额外隐藏或补返回；仍不额外提供关闭详情按钮。
* 展开态右列保留空详情作为导航栈底：聊天、会话一级页面（顶部搜索/加好友等）及迁移的分区子页面按普通栈中页展示，页面自身返回按钮存在即展示；示例自适应导航删除“按栈索引隐藏/强制显示页面返回按钮”的规则，页面自身显隐为唯一来源。
* 侧栏数量角标背景色默认跟随 `selectedTintColor`（皮肤主题色）：飞书/NormalUI 使用 #337EFF，微信/FunUI 使用 #58BE6B；不再给 Normal 固定黑底，也不再在示例里固化主题色快照。

### Bug Fixes
* `NENavigationView.setBackButtonTitle` 统一渲染皮肤返回箭头，文本只保留为无障碍标签，不再出现「取消」「关闭」文本返回。
* 修复收藏、Pin、聊天设置等使用 `ChatNavigationView`（`NENavigationView` 子类）的页面返回按钮未迁移到侧栏：改为沿继承链识别标题栏子类。
* 修复页面转场时导航栏返回/右侧按钮先展示后隐藏的闪烁：在 `willShow` 阶段提前压制页面原入口，并在页面切换导航模式（自绘 ↔ 系统导航）时重建侧栏绑定。
* 自绘标题栏的「取消」返回入口统一为返回箭头：转发选择、转发已选、Fun 会话搜索、Fun 聊天记录搜索；新增 `NECommonUIKit.NEUnifiedBackButton`（与导航栏返回箭头同源，原文案仅保留为无障碍标签）。弹层/Alert 的取消按钮保持文本动作。
* 侧栏数量角标改挂承载容器，避免被圆形按钮描边压住。
* 列内覆盖页（分组名称表单、文本详情、语言面板等）展示期间侧栏只保留关闭入口，关闭后恢复承载页返回。
* 聊天记录日期选择器与生日选择器入口迁移到侧栏，并按当前姿态重算尺寸。
* 折叠态从通讯录进入会话，返回后回到来源分区；展开态右列恢复会话列表占位。

## 10.9.70(2026-10-26)
### New Features
* 首个版本：提供 Compact 单页、Medium/Expanded 双栏与右侧 navigation rail 的自适应呈现组件。
* 提供 `NEAdaptiveShellViewController`、`NEChatDetailHostController` 和 `NEConversationNavigationCoordinator` 等公开接线能力，窗口变化时复用已有导航栈与聊天实例。
