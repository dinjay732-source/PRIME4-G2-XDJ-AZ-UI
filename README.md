# AlphaTheta XDJ-AZ UI Theme (`xdj-az-ui-theme`) for EngineX OS

A complete AlphaTheta XDJ-AZ inspired interface overhaul for **EngineX OS 5.4.0.3 +**, featuring Rekordbox monochrome blue waveforms, a redesigned Rekordbox-style browser with inline deck loading, and a dedicated right-hand Beat FX sidebar with 14 Pioneer-tuned `(AZ)` effect presets.

---

## 1. Requirements & Hardware Compatibility
* **Operating System**: **EngineX OS 5.4.0.3 +** installed on your console.
* **Supported Hardware**: **Denon DJ PRIME 4 G2 (`jp24`)**, **SC LIVE 4 (`jc11`)**, and **SC LIVE 2 (`jc11s`)** *(note: original PRIME 4 and PRIME 4+ units use a different hardware board architecture and are not supported by this EngineX OS build)*.
* **Theme Package**: `xdj-az-ui-theme-3.0.0.tar.gz`.

---

## 2. Installation via EngineX Mod Hub
1. **Connect** your DJ console and computer/phone to the same Wi-Fi network (or via Ethernet/USB).
2. Open your browser and navigate to the console's **Web Console** (`http://<CONSOLE-IP>:8080`).
3. Open the **EngineX Mod Hub** section.
4. Drag and drop (or select) **`xdj-az-ui-theme-3.0.0.tar.gz`** into the upload box.
5. Wait for the confirmation banner and **restart the UI service** (via the *Restart UI* button in the Web Console or by rebooting the console).

---

## 3. How to Use the XDJ-AZ Interface

### Boot & Source Selection (`SOURCE`)
* At power-on, the console stays on the **`SOURCE`** selection screen instead of automatically jumping into the internal SATA SSD, letting you choose between your **Internal SSD, USB drives, SD card, or Streaming services**.

### Performance View (2-Deck & 4-Deck) & Blue Waveforms
* **Rekordbox Blue Waveforms**: Swipe down from the top bar to open **Control Center → Waveform Style** and tap **`BLUE`** to enable locked monochrome blue waveforms across both 2-deck and 4-deck layouts.
* **XDJ-AZ Deck Readouts**: High-contrast white **BPM** box, **REMAIN / TIME** display, **Quantize (`Q`)** badge, and **Pitch (%)** readout styled after the XDJ-AZ.

### Browser & Inline Track Loading (`LOAD 1 / 2 / 3 / 4`)
* **Left Sidebar**: XDJ-AZ style navigation icons (`SOURCE`, `ARTIST`, `ALBUM`, `TRACK`, `KEY`, `PLAYLIST`, `HISTORY`, `MATCHING`, `FOLDER`, `REC`).
* **One-Tap Inline Load**: Highlighting a track displays inline **`LOAD 1`** and **`LOAD 2`** buttons (or **`LOAD 3`** and **`LOAD 4`** in 4-deck mode) directly on the track row.

### Right-Hand `BEAT FX` Sidebar & 14 `(AZ)` Presets
1. **Open / Close Drawer**: Tap the **`BEAT FX`** tab on the right edge of the waveform view.
2. **Select Effect**: Tap the active effect name box to open **`SELECT BEAT FX`** and pick any of the **14 Pioneer-calibrated `(AZ)` presets** at the bottom of the list (`DELAY (AZ)`, `ECHO (AZ)`, `PING PONG (AZ)`, `SPIRAL (AZ)`, `REVERB (AZ)`, `TRANS (AZ)`, `FILTER (AZ)`, `TRIPLET FILTER (AZ)`, `FLANGER (AZ)`, `PHASER (AZ)`, `ROLL (AZ)`, `TRIPLET ROLL (AZ)`, `HELIX (AZ)`, `MOBIUS (AZ)`).
3. **Channel Routing**: Select **`1`**, **`2`**, **`3`**, **`4`**, or **`MAIN`** in the right sidebar to route the effect.
4. **Beat Division, X-Pad & Depth**:
   * Use **`< BEAT >`** or the **`1/4`, `1/2`, `3/4`, `1/1`** grid buttons to set the rhythmic division.
   * Slide across the horizontal **X-Pad** to sweep time/frequency in real time.
   * Adjust the **`DEPTH / LEVEL`** bar to control the wet/dry intensity.
5. **Engage Effect**: Toggle **`USE FX1 PADDLE`** to link the sidebar effect to your hardware **FX1** paddle, or touch the **X-Pad** directly for momentary touch activation.

---

## 4. How to Disable or Uninstall
1. Open the **Web Console** (`http://<CONSOLE-IP>:8080`) → **EngineX Mod Hub**.
2. Click **Disable** or **Uninstall** next to **`xdj-az-ui-theme`** and restart the UI to immediately restore the stock Engine OS interface.
