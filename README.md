# 云宠 (CloudPet) - iOS 桌面养宠 App

一款适配 iPhone 的 Q 版卡通手绘风桌面养宠 App（iOS 17+），支持：
- **主 App 互动房间**：轻点摸宠、喂食、陪玩、睡觉/唤醒、切换「小橘猫 / 小柴犬」及改名。
- **主屏幕 & 锁屏小组件 (WidgetKit)**：支持小号、中号桌面小组件及锁屏组件，可在桌面直接点击「喂食」「陪玩」。
- **灵动岛 & 实时活动 (ActivityKit)**：把宠物放进 iPhone 灵动岛与锁屏实时活动卡片。

## 目录结构

- `project.yml`：XcodeGen 项目配置（自动生成双 Target 与 App Group）。
- `Shared/`：主 App 与小组件共享的宠物状态模型、Q 版卡通手绘视图、Live Activity 属性。
- `CloudPetApp/`：主 App 界面与状态控制。
- `CloudPetWidget/`：桌面小组件（含交互按钮）与灵动岛/锁屏实时活动。
- `.github/workflows/build-ios.yml`：GitHub Actions 云端 macOS 编译脚本。

## 没有 Mac 如何在 Windows 上编译安装到 iPhone

1. 将本项目推送到你的 GitHub 仓库（公开仓库可免费无限使用 GitHub Actions macOS Runner）。
2. 在 GitHub 仓库的 **Actions** 页面运行 **Build Unsigned iOS IPA**（或推送后自动触发）。
3. 构建完成后，在底部 **Artifacts** 下载 `CloudPet-ipa` 并解压得到 `CloudPet.ipa`。
4. 在 Windows 上使用 **Sideloadly** 或 **AltStore** 连接 iPhone，使用你的 Apple ID 签名并安装 `CloudPet.ipa`（注意：免费个人 Apple ID 签名每 7 天需续签一次，且部分系统对免费账号的 App Group / Live Activities 权限有限制，若小组件数据不同步，建议在 Sideloadly 中保持自动匹配 Bundle ID）。
