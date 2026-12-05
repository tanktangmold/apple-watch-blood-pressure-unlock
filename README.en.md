# Unlock Apple Watch Blood Pressure Notifications (and more) by Region

[中文](README.md) ｜ [日本語](README.ja.md) ｜ **English**

In Japan, mainland China, and other regions, some Apple Watch health features — **Hypertension (high blood pressure) notifications** and **Sleep Apnea notifications** — are not yet approved by regulators, so the Health app's "Health Checklist" shows them as **Not Available**.

This project uses the open-source tool [iap2loc](https://github.com/D1ngtalk/iap2loc) (GPL-3.0) to emulate an **MFi location accessory** on a Mac, pushing chosen coordinates to the iPhone over **Bluetooth**. The iPhone then believes it is in a supported region (Hong Kong, the US, etc.), which makes the **Set Up** buttons for these features appear. **Setting it up once lasts long-term** — you can go back to your real region and keep using them.

> **Confirmed working**: Apple Watch Series 10 + iPhone (iOS 26) + macOS 27, physically located in Japan. Hypertension notifications successfully enabled.

---

## ⚠️ Read First

- **Only do this on devices you own.** The iap2loc author explicitly states the tool is for protocol research / compliance testing on your own devices only.
- **These features provide health reference information and are not a substitute for professional medical diagnosis.** Hypertension notifications have age/health eligibility limits (see below).
- This project is based on GPL-3.0 iap2loc and provides **only usage instructions and wrapper scripts**; it distributes no MFi identity material. iap2loc's bundled build ships its own identity, bound to the current Mac on first run.
- Spoofing location to bypass regional restrictions is a gray-area action that may violate Apple's terms of service. Proceed at your own risk.

---

## Prerequisites

| Item | Requirement |
|------|-------------|
| Apple Watch | **Series 9 / Ultra 2 or later** (SE not supported) |
| iPhone | iPhone 11+, **iOS 26+** |
| watchOS | **26+** |
| Mac | Apple Silicon or Intel, macOS |
| Connection | iPhone and Mac **signed into the same Apple ID** (auto Bluetooth pairing) |

**Hypertension notification extra limits**: age **22+**, not pregnant, no prior hypertension diagnosis.

> 💡 **Note**: The method is often described as "push over USB", but on **macOS iap2loc uses Bluetooth**, not USB. An iPhone on the same Apple ID pairs automatically via iCloud — no manual Bluetooth connection needed.

---

## Quick Start

```bash
# 1. Download & install iap2loc (bundled build, MFi identity included)
sh scripts/setup.sh

# 2. Do the two manual steps setup.sh prints:
#    - xattr -dr com.apple.quarantine ~/Library/Caches/accessory-location/iap2loc.app
#    - Double-click iap2loc.app, grant Bluetooth permission (console opens at 127.0.0.1:8737)

# 3. Set location to Hong Kong and connect the iPhone
sh scripts/locate.sh 香港

# 4. Follow the prompts on the iPhone to enable features

# 5. Clean up
sh scripts/stop.sh
```

---

## Step-by-Step

### Step 1: Install

```bash
sh scripts/setup.sh
```
Auto-detects your CPU architecture, downloads the matching `iap2loc-macos-*-bundled.dmg` from GitHub Releases, mounts it, and extracts `iap2loc.app` into `~/Library/Caches/accessory-location/`.

### Step 2: Authorize (manual, required)

macOS security requires you to do these two yourself:

```bash
# Remove the download quarantine attribute
xattr -dr com.apple.quarantine ~/Library/Caches/accessory-location/iap2loc.app

# Open the folder
open ~/Library/Caches/accessory-location/
```

In Finder, **double-click `iap2loc.app`**:
- "cannot verify developer" → click **Open**, or go to **System Settings → Privacy & Security** and click **"Open Anyway"** at the bottom
- When the **Bluetooth permission** prompt appears → click **Allow**

> iap2loc is ad-hoc signed locally and not notarized by Apple. Only open it if you trust its source and build. **Do not disable Gatekeeper globally.**

Once launched, it auto-opens the browser console at `http://127.0.0.1:8737/`. Seeing the map UI means success.

### Step 3: Set location + connect

```bash
sh scripts/locate.sh 香港
```
The script auto-finds the iPhone among paired Bluetooth devices, sets the target coordinates, creates a session, and monitors the handshake.

`auth=True` means **MFi authentication passed** and coordinates are streaming.

Presets: `香港` (Hong Kong — blood pressure / sleep apnea), `澳门` (Macau), `旧金山` (San Francisco), `纽约` (New York), `伦敦` (London).
Custom: `sh scripts/locate.sh 22.2969 114.1722` (latitude longitude).

### Step 4: Enable on the iPhone

1. **Settings → Privacy & Security → Location Services** → turn Off, wait 10s, turn On again
   (key step: forces the iPhone to re-request coordinates from the accessory)
2. Open **Maps**, tap the locate arrow, confirm the blue dot jumped to the target city
3. Open **Health → profile photo (top right) → Health Checklist**
4. For each feature showing "Not Available", tap **Set Up** and complete:
   - **Hypertension (blood pressure) notifications**
   - **Sleep Apnea notifications**

### Step 5: Clean up

```bash
sh scripts/stop.sh
```
Stops the push and quits iap2loc. Then on the iPhone turn off Airplane Mode (if enabled) and confirm your location is back to normal.

---

## Which features depend on location, and which don't?

| Feature | Location-based? | Notes |
|---------|----------------|-------|
| Hypertension notifications | ✅ Yes | Set Up button appears after location is Hong Kong / US |
| Sleep Apnea notifications | ✅ Yes | Same as above |
| AFib History / ECG | ❌ **No** | Unrelated to location. In the Health app's **heart health questionnaire**: requires age 22+ and answering **"Yes, diagnosed by a doctor"** for a heart condition. Answering "No" hides it. |

---

## Maintenance Notes

- **The first 30 days are a baseline collection period**: the Watch silently gathers data and sends **no notifications** during this time. This is normal.
- **Do not manually turn off** an enabled feature. Re-enabling requires running this flow again.
- After a **major OS update**, if a feature gets reset: re-run `sh scripts/locate.sh 香港` and repeat steps 3–4.

---

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md) (Chinese / Japanese). Common issues:
- CLI `iap2loc devices` hangs with no output → Bluetooth permission not granted; you must GUI-launch the app first by double-clicking
- Location won't change → real GPS overrides the accessory coordinates; toggle Location Services off/on, or use Airplane Mode (but manually turn Bluetooth back on)
- Session `link=Dead` → Bluetooth dropped; re-run locate.sh

---

## Credits & License

- Core tool: [D1ngtalk/iap2loc](https://github.com/D1ngtalk/iap2loc) (GPL-3.0). This repo's scripts call its Web API (`127.0.0.1:8737`).
- This repo's scripts and docs are released under GPL-3.0, consistent with iap2loc. See [LICENSE](LICENSE).
