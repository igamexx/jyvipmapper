# JYVIPMapper

佳影游戏厅 VIP 映射工具 - iOS App

## 功能
- 本地 HTTP 服务器 (端口 1203)，自动返回 VIP 响应
- Darwin 通知发送器
- Plist 修补器

## 编译
使用 [ios-ipa-builder](https://github.com/musnm/ios-ipa-builder) 编译：
1. Fork ios-ipa-builder
2. 将此项目推送到你的 GitHub
3. 在 Actions 中运行 workflow: kind=xcode, app_name=jyvipmapper

## 安装
用 TrollStore 直接安装产出的 unsigned IPA。
