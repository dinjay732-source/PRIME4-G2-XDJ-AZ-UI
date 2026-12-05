# AlphaTheta XDJ-AZ Custom UI Theme for Denon DJ PRIME 4 G2 (EngineX OS 5.4.0.1)

Custom pure-declarative QML UI overhaul bringing the club-standard **AlphaTheta XDJ-AZ** screen layout, **14 XDJ-AZ Beat FX presets**, classic **Rekordbox Monochrome Blue Waveforms**, and high-density browsing natively to the **Denon DJ PRIME 4 G2** running **EngineX OS 5.4.0.1** — while keeping 100% of Denon's standalone capabilities intact.

> **ℹ️ Compatibility Note:**  
> Built and verified on **EngineX OS 5.4.0.1** (tested on **Denon DJ PRIME 4 G2**). Installing via the **EngineX OS Mod Hub** keeps the theme safely managed and reversible.

---

## Key Features

- **AlphaTheta XDJ-AZ Performance View (2 & 4 Decks):**
  - Full-width top-mounted scrolling waveforms with left deck status sidebar (`DECK 1–4` badge, dynamic USB/SD/SSD/Streaming source indicator, real track `KEY`, Beat Jump display, `QUANTIZE` badge, and interactive `EJECT` button).
  - High-contrast white-framed BPM readout boxes across both 2-deck and 4-deck layouts.
  - Denon-colored Hot Cue `A–H` overview markers aligned above the waveform overview.
- **Rekordbox Monochrome Blue Waveforms:**
  - Classic CDJ/Rekordbox blue monochrome waveform palette selectable directly in **Control Center** and **Preferences** alongside `Denon`, `RGB`, and `3-Band` (with persistent Blue palette lock).
- **14 AlphaTheta XDJ-AZ Beat FX Presets (Main FX & Touch FX):**
  - Includes `Delay (AZ)`, `Echo (AZ)`, `Ping Pong (AZ)`, `Spiral (AZ)`, `Reverb (AZ)`, `Trans (AZ)`, `Filter (AZ)`, `Triplet Filter (AZ)`, `Flanger (AZ)`, `Phaser (AZ)`, `Roll (AZ)`, `Triplet Roll (AZ)`, `Helix (AZ)`, and `Mobius (AZ)` with real-time parameter modulation.
  - Unlocks the on-screen **Main FX** toggle in **Settings → Preferences** for PRIME 4 G2.
- **High-Density XDJ-AZ Track Browser:**
  - Compact dark track list with inline waveform previews, sharp typography, and streamlined metadata columns.
- **100% Web Console Mod Hub Compatible:**
  - Pure declarative QML overlay (`17` files, every single QML file under **79 KiB**, well within the 512 KiB Web Console upload limit — no helper binaries or Python required).

---

## Installation

### Option 1: EngineX OS Mod Hub (Recommended — 1-Click Install)
1. Download **`xdj-az-ui-theme-1.3.1.tar.gz`** from the [Releases](https://github.com) page (or from `dist/xdj-az-ui-theme-1.3.1.tar.gz`).
2. Open your console's **EngineX OS Web Console** (`http://<console-ip>:8080`) in a browser on the same network.
3. Go to **Mod Hub**, drag & drop **`xdj-az-ui-theme-1.3.1.tar.gz`** into the upload box, and enable **AlphaTheta XDJ-AZ UI + Beat FX & Rekordbox Blue Waveforms**.

### Option 2: Manual SSH / Script Install
Clone this repository on your Mac/PC and run the included installer against your console IP:
```bash
git clone https://github.com
cd PRIME4-G2-XDJ-AZ-UI
./install.sh <console-ip>
```

---

## Mod Package Specification (`v1.3.1`)

| Field | Value |
| :--- | :--- |
| **Mod ID** | `xdj-az-ui-theme` |
| **Version** | `1.3.1` |
| **Category** | `ui` (Pure declarative QML overlay) |
| **License** | MIT |
| **Package** | `dist/xdj-az-ui-theme-1.3.1.tar.gz` (`105451` bytes / `103 KB`) |
| **SHA-256** | `05b4bce2391d3fa722edb027cf0e285936c2753b211e936137c406736ad5ba4c` |
| **Tested Hardware** | Denon DJ PRIME 4 G2 (`EngineX OS 5.4.0.1`) |

---

## Credits
- Built for [EngineX OS](https://github.com) by `@Cd1s`.
- Designed, tested, and maintained by `@dinjay732-source`.

---

## Community & Feedback

Have questions, feedback, photos of your setup, or feature requests for future versions?
- Join the direct conversation in **[GitHub Discussions](https://github.com)**.
- Track official EngineX OS Mod Hub review on **[EngineX-OS Issue #416](https://github.com)**.
