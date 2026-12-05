# Apple Watch 健康功能地区解锁（高血压通知等）

**中文** ｜ [日本語](README.ja.md) ｜ [English](README.en.md)

在日本 / 中国大陆等地区，Apple Watch 的部分健康功能（**高血压通知**、**睡眠呼吸暂停通知**）因监管审批未开放，健康 App 的"健康核对清单"里显示为**不可用**。

本项目用开源工具 [iap2loc](https://github.com/D1ngtalk/iap2loc)（GPL-3.0）在 Mac 上模拟一个 **MFi 定位配件**，通过**蓝牙**向 iPhone 下发指定坐标，让 iPhone 以为自己在香港 / 美国等已开放地区，从而让这些功能出现**开通入口**。**开通一次长期有效**，之后回到原地区正常使用。

> **实测成功**：Apple Watch Series 10 + iPhone (iOS 26) + macOS 27，物理位置在日本，成功开通高血压通知。

---

## ⚠️ 必读

- **仅限在你本人拥有的设备上操作。** iap2loc 作者明确声明该工具仅用于协议研究 / 合规测试，仅在自有设备上使用。
- **这些功能提供健康参考信息，不能替代专业医疗诊断。** 高血压通知等有年龄、健康状况等使用限制（见下）。
- 本项目基于 GPL-3.0 的 iap2loc，仅提供**使用流程说明和封装脚本**，不分发任何 MFi 身份材料。iap2loc 的 bundled 版本自带身份，首次运行绑定到当前 Mac。
- 改定位属于绕过地区限制的灰色操作，可能违反 Apple 服务条款，风险自负。

---

## 前置条件

| 项目 | 要求 |
|------|------|
| Apple Watch | **Series 9 / Ultra 2 及以后**（SE 不支持） |
| iPhone | iPhone 11+，**iOS 26+** |
| watchOS | **26+** |
| Mac | Apple Silicon 或 Intel，macOS（本流程基于 macOS） |
| 连接 | iPhone 与 Mac **登录同一 Apple ID**（会自动蓝牙配对） |

**高血压通知额外限制**：年满 **22 岁**、未怀孕、未被诊断过高血压。

> 💡 **注意**：原始方案常说"USB 推送"，但 iap2loc 在 **macOS 上走蓝牙**，不是 USB。iPhone 与 Mac 同 Apple ID 会通过 iCloud 自动配对，无需在蓝牙设置里手动连接。

---

## 快速开始

```bash
# 1. 下载安装 iap2loc（bundled 版，内置 MFi 身份）
sh scripts/setup.sh

# 2. 按 setup 的提示手动做两步：
#    - xattr -dr com.apple.quarantine ~/Library/Caches/accessory-location/iap2loc.app
#    - 双击打开 iap2loc.app，授予蓝牙权限（会打开控制台 127.0.0.1:8737）

# 3. 设置定位到香港并连接 iPhone
sh scripts/locate.sh 香港

# 4. 按脚本提示在 iPhone 上开通功能

# 5. 收尾
sh scripts/stop.sh
```

---

## 详细流程

### 第 1 步：安装

```bash
sh scripts/setup.sh
```
自动识别 CPU 架构，从 GitHub Release 下载对应的 `iap2loc-macos-*-bundled.dmg`，挂载并提取 `iap2loc.app` 到 `~/Library/Caches/accessory-location/`。

### 第 2 步：授权（必须手动）

macOS 的安全机制要求这两步由你亲自操作：

```bash
# 移除下载文件的隔离标记
xattr -dr com.apple.quarantine ~/Library/Caches/accessory-location/iap2loc.app

# 打开所在文件夹
open ~/Library/Caches/accessory-location/
```

在 Finder 里**双击 `iap2loc.app`**：
- 弹出"无法验证开发者" → 点**打开**，或去 **系统设置 → 隐私与安全性**，底部点**"仍要打开"**
- 弹出**蓝牙权限**请求 → 点**允许**

> iap2loc 是本地临时(ad-hoc)签名、未经 Apple 公证的应用。只在你信任其源码和构建来源时批准打开，**不要全局关闭 Gatekeeper**。

应用启动后会自动打开浏览器控制台 `http://127.0.0.1:8737/`。看到地图界面即成功。

### 第 3 步：设置定位 + 连接

```bash
sh scripts/locate.sh 香港
```
脚本会：自动从已配对蓝牙设备中找到 iPhone → 设置目标坐标 → 建立会话 → 监控握手状态。

看到 `auth=True` 即表示 **MFi 认证通过**，坐标正在推送。

预设地点：`香港`（高血压 / 睡眠呼吸暂停）、`澳门`、`旧金山`、`纽约`、`伦敦`。
也可自定义：`sh scripts/locate.sh 22.2969 114.1722`（纬度 经度）。

### 第 4 步：iPhone 端开通

1. **设置 → 隐私与安全性 → 定位服务** → 关掉，等 10 秒，再打开
   （这一步很关键，强制 iPhone 重新向配件请求坐标）
2. 打开**「地图」**，点定位箭头，确认蓝点跳到了目标城市
3. 打开**「健康」App → 右上角头像 → 健康核对清单**
4. 把显示"不可用"的功能逐个点**「设置」**完成开通：
   - **高血压通知**
   - **睡眠呼吸暂停通知**

### 第 5 步：收尾

```bash
sh scripts/stop.sh
```
停止推送、退出 iap2loc。然后在 iPhone 上关掉飞行模式（如果开了）、确认定位恢复。

---

## 哪些功能靠改定位，哪些不靠？

| 功能 | 靠改定位？ | 说明 |
|------|-----------|------|
| 高血压通知 | ✅ 是 | 定位到香港/美国后出现开通入口 |
| 睡眠呼吸暂停通知 | ✅ 是 | 同上 |
| 房颤迹象记录 / ECG | ❌ **否** | 与定位无关。在健康 App 的**心脏健康问卷**里：需年满 22 岁、且回答**"曾被医生诊断过"**相关心脏问题才会开通。之前答"否"就不会出现。 |

---

## 维护提醒

- **前 30 天为基线采集期**：手表在后台默默收集数据，期间**不会有通知**，属正常现象。
- **不要手动关闭**已开通的功能开关。关了再想开，需要重跑本流程。
- **系统大版本更新**后若功能被重置：重新运行 `sh scripts/locate.sh 香港`，重复第 3~4 步即可。

---

## 排障

遇到问题见 [docs/troubleshooting.md](docs/troubleshooting.md)。常见：
- 命令行 `iap2loc devices` 卡住无输出 → 蓝牙权限没给，必须先 GUI 双击打开一次
- 定位不跳转 → 真实 GPS 覆盖了配件坐标，关掉定位服务再开 / 开飞行模式（但要手动把蓝牙重新打开）
- 连接 `link=Dead` → 蓝牙断了，重新运行 locate.sh

---

## 致谢与许可

- 核心工具：[D1ngtalk/iap2loc](https://github.com/D1ngtalk/iap2loc)（GPL-3.0），本仓库脚本调用其 Web API（`127.0.0.1:8737`）。
- 本仓库的脚本与文档以 GPL-3.0 发布，与 iap2loc 保持一致。详见 [LICENSE](LICENSE)。
