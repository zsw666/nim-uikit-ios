# 制品构建与发布接线

> v9（`release/imkit_v9.8.0`）说明：本节内容迁移自 v10。v9 目前以源码 pod `:path` 方式接入，
> `NEAdaptiveUIKit.podspec` 的二进制默认地址为空（走源码路径）；发版时再按 v9 的
> `netease-im-specs` + `yx-web-nosdn` CDN 补 `NEADAPTIVE_UIKIT_ARTIFACT_URL`。

> **v9 现状（2026-11-26）**：v9 分支没有 `xkit_im_push.py` / `build_frame.sh`，上面 v10 的命令在本分支不可直接用；
> 完整发布清单见 [`docs/ios-v9-9.8.0-release.md`](../../../docs/ios-v9-9.8.0-release.md)。发布前必须把
> `NEAdaptiveUIKit.podspec` 的 `adaptive_default_artifact_url` 写成本次 NOS 地址并走 http 分支——
> 默认的 git source 是内网 SSH 地址，外部接入方无法解析。

组件自身无外部依赖。`build_frame.sh`（需从 xkit-ios 复制到 `iOS/`）通过 Pods target 构建 device arm64 与 simulator arm64/x86_64，生成 `NEAdaptiveUIKit.xcframework`、版本 ZIP、符号制品并校验架构。

从 IMUIKitSwift 运行以下命令。dry-run 仅检查元数据并打印计划，不构建、不上传、不修改 Podspec：

```sh
python3 xkit_im_push.py --dry-run --kit NEAdaptiveUIKit
python3 xkit_im_push.py --prepare --kit NEAdaptiveUIKit
```

首次构建先安装本地源码 Pods；Demo 应含本地 NEAdaptiveUIKit target。`--pod-install` 刷新 Pods，应由宿主维护者决定是否使用。prepare 不执行外部发布。构建后 ZIP 位于 `build/NEAdaptiveUIKit_iOS_v<version>.framework.zip`。

Podspec 的 `adaptive_default_artifact_url` 当前为 nil，表示尚未配置在线二进制制品。提供实际 HTTPS URL 可检查二进制分支：

```sh
NEADAPTIVE_UIKIT_ARTIFACT_URL='<verified-artifact-url>' pod ipc spec NEAdaptiveUIKit/NEAdaptiveUIKit.podspec
```

`USE_SOURCE_FILES=true` 始终使用源码。环境未指定 URL 且默认 URL 为 nil 时仍使用源码，不产生虚构下载地址。release pipeline 在上传成功后调用 `updateDownloadURL` 写入真实 URL，再校验版本路径和归档名；只有此后才可发布二进制 Podspec。发布仍要求现有 `--publish --confirm-publish <configured-version>` 授权；本次任务未上传或发布。

SPM binary package 的 NEAdaptiveUIKit wrapper 依赖为空；生成 package 同时登记产品/二进制 target。真实 URL 与 checksum 来自已上传核验的 ZIP。源码 Package 可直接用于独立客户宿主，SDK/UI 业务 Pods 继续按原方式接入。
