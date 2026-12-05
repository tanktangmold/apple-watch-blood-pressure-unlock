# 排障

**中文** ｜ [日本語](troubleshooting.ja.md)

## 命令行 `iap2loc devices` / `run` 卡住、无任何输出

**原因**：macOS 没给蓝牙权限。命令行直接运行不会弹权限窗。

**解决**：必须先在 Finder 里**双击 `iap2loc.app`**，在弹出的蓝牙权限请求里点"允许"。授权后用 **Web 控制台 / API**（`127.0.0.1:8737`）操作，比命令行可靠。本项目的 `locate.sh` 走的就是 Web API。

检查权限：系统设置 → 隐私与安全性 → 蓝牙，确认 iap2loc 在列表里且已勾选。

---

## "无法验证开发者" / 应用打不开

iap2loc 是 ad-hoc 签名、未公证的应用。

1. 先移除隔离标记：`xattr -dr com.apple.quarantine ~/Library/Caches/accessory-location/iap2loc.app`
2. 双击打开，若仍被拦：系统设置 → 隐私与安全性 → 滚到底部 → 对 iap2loc 点**"仍要打开"**

**不要**用 `sudo spctl --master-disable` 全局关闭 Gatekeeper。

---

## 定位不跳转 / 跳回真实位置

iPhone 同时用 GPS、WiFi、蜂窝多个定位源，配件坐标只是其中之一。真实 GPS 信号强时会覆盖配件坐标。

**办法（按顺序试）**：
1. 设置 → 隐私与安全性 → 定位服务 → **关掉等 10 秒再开**（最有效，强制重新向配件要坐标）
2. 打开地图后**点定位箭头**手动刷新
3. 开**飞行模式**切断蜂窝/WiFi 定位，然后**手动把蓝牙重新打开**（飞行模式会关蓝牙，必须重开，否则推送断）
4. 室内 GPS 信号弱时配件坐标更容易生效

> 实测：首次关闭定位服务再打开的瞬间，iPhone 最容易采用配件坐标。抓住这个窗口打开健康 App 操作。

---

## 会话 `link=Dead` / `running=False`

蓝牙连接断了（常见于刚开飞行模式时）。

**解决**：确认 iPhone 蓝牙已开 → 重新运行 `sh scripts/locate.sh <地点>`，脚本会清掉死会话重建。

---

## 建会话返回 `ok=False` / `link=Idle`

上一个会话的蓝牙资源还没释放。

**解决**：等 3~5 秒再重试。`locate.sh` 已内置 `stop-all` + 延时，直接重跑即可。

---

## iPhone 没出现在设备列表

- 确认 iPhone 与 Mac **登录同一 Apple ID**（通过 iCloud 自动配对，蓝牙设置里看不到也连不了，属正常）
- 确认 iPhone 蓝牙已开、解锁、靠近 Mac
- 在控制台点"刷新"，或 `curl -s http://127.0.0.1:8737/api/devices`

---

## `subscribed=False` 一直不变

iPhone 没向配件订阅定位。多半是 **iPhone 定位服务关着**。打开定位服务、打开地图（会触发请求），通常几秒内变 `True`。

> 注意：iPhone 是间歇性订阅——拿到几帧坐标后可能暂时取消订阅，`sent` 数字停一会儿是正常的。
