# AlphaTheta XDJ-AZ UI Skin & Pioneer Blue Waveform for Denon DJ PRIME 4 G2

A custom QML interface theme for **Denon DJ PRIME 4 G2** (running EngineX-OS) inspired by the **AlphaTheta XDJ-AZ** and **Pioneer DJ / Rekordbox**, including a dedicated **Blue Waveform** palette selector in both the Control Center and Settings.

## Features

### 1. AlphaTheta XDJ-AZ Performance View
- **Top-Down Hierarchy**: Large high-contrast waveforms on top over a `#000000` pure black background, **Hot Cue / Performance Pads** and **FX** positioned directly *above* the deck strip, and all playing decks anchored cleanly at the bottom.
- **Deck Styling**: AlphaTheta-inspired deck accent colors (`#0088EE`, `#FF4400`, `#00CC66`, `#FFAA00`) on `#05070A` dark graphite cards, rectangular 4-step Phase Meter, and clean sans-serif typography.

### 2. Rekordbox / XDJ-AZ Browse View
- **Zebra-Striped Tracklist**: Alternating `#000000` (pure black) and `#16191F` (dark anthracite) rows separated by crisp `1px` (`#262C36`) hairline dividers.
- **Inline Track Preview Waveforms**: Left-side waveform overview column enabled for instant touch scrubbing/previewing.
- **Harmonic Key Badges**: Solid `#00D65B` green rectangular badges with bold black text for harmonically compatible keys.
- **Source Sidebar**: Metallic `#2B303A` tint on the far-left navigation buttons (`SOURCE`, `PLAYLIST`, `TRACK`, `HISTORY`, `MATCHING`, `FOLDER`).

### 3. Pioneer / Rekordbox "Blue" Waveform Mode
- Adds a 4th **`BLUE`** option alongside `DENON`, `RGB`, and `3BAND` in:
  - **Control Center** quick tile (`DENON | RGB | 3BAND | BLUE` with live swatch preview).
  - **Preferences -> Waveform Style**.
- **Color Calibration**:
  - **Low**: `#0068FF` (past: `#00327A`)
  - **Mid**: `#00C8FF` (past: `#006480`)
  - **High**: `#FFFFFF` / `#E8FBFF` (past: `#7A99A3`)
- Persistent across track loads without being reset by backend polling.

## Installation

1. Make sure SSH access is enabled on your **PRIME 4 G2** (running EngineX-OS) and your computer is on the same network.
2. Back up your existing `/data/enginex/ui/packs/en/Skins` folder first:
   ```bash
   scp -r root@<CONSOLE_IP>:/data/enginex/ui/packs/en/Skins ./Skins-Backup
   ```
3. Run the installer script passing your console's IP address:
   ```bash
   chmod +x install.sh
   ./install.sh 192.168.0.214
   ```

## Compatibility
- Tested on **Denon DJ PRIME 4 G2** (AArch64).
- Modifies only existing stock QML paths in the active UI pack—no core binary patches or unmapped files required.
