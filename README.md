> ⚠️ **WARNING — Do NOT update to official Denon Engine OS 5.4!**  
> This custom UI is verified **exclusively for EngineX-OS (5.3.0.5 r2)**.  
> Installing the official Denon **5.4** firmware update will overwrite the system partition and remove **EngineX-OS** along with this custom UI. Stay on **EngineX-OS 5.3.0.5 r2** until a compatible EngineX-OS release is available.

# AlphaTheta XDJ-AZ Custom UI Theme for Denon DJ PRIME 4 G2 (EngineX-OS)

Custom QML interface overhaul bringing the club-standard **AlphaTheta XDJ-AZ** screen layout, **Classic CDJ Monochrome Blue Waveforms**, and **Rekordbox-style browsing** natively to the **Denon DJ PRIME 4 G2** (verified on **EngineX-OS 5.3.0.5 r2**), while keeping 100% of Denon's standalone capabilities intact.

---

## ✨ Key Features

* **Classic CDJ Monochrome "Blue" Waveform Mode:**
  * Authentic single-tone monochrome blue waveform (`#0077FF` / `#00367A`) inspired by classic Pioneer CDJ-1000 / CDJ-2000 players across main scrolling waveforms, deck overviews, and library previews—selectable in both the Control Center and **Settings -> Waveform Style**.
* **1:1 AlphaTheta XDJ-AZ & Rekordbox Browse View:**
  * Exact XDJ-AZ row order with zero wasted gaps: **Flush-left Waveform Preview (`#0077FF`) → Square Album Cover → Track Title & Artist**.
  * Clean Expanded Browse View with unobstructed columns for Key, Duration, Title, Artist, and BPM.
  * Full 10-icon vertical left sidebar (`SOURCE`, `ARTIST`, `ALBUM`, `TRACK`, `KEY`, `PLAYLIST`, `HISTORY`, `MATCHING`, `FOLDER`, `REC`) with crisp square artwork across **Beatport**, **Deezer**, and local drives.
* **AlphaTheta XDJ-AZ Performance View (2-Deck & 4-Deck):**
  * High-contrast scrolling waveforms on pure black with Performance Pads and FX positioned right above the bottom deck strip.
  * Left Waveform Status Sidebar with active `DECK 1–4` badges, an interactive touch **Eject (`⏏`)** button, per-deck dynamic source detection (`USB`, `SD`, `SSD`, `SPOTIFY`, `DEEZER`, `TIDAL`, `BEATPORT`, `BEATSOURCE`, `SOUNDCLOUD`, `NETEASE`), live track `KEY`, `BEAT JUMP` size, and `Q` (Quantize) status.
  * Full-width bottom waveform overviews with 1:1 touch needle-drop scrubbing, `REMAIN` / `TIME` counters, framed white BPM boxes, and hardware-synced `A–H` Hot Cue squares.
* **100% Native Performance:**
  * Preserves native 4-Part Stems, streaming services, and Rekordbox USB playback.

---

## 🚀 Quick Installation Guide

**Requirements:** Denon DJ PRIME 4 G2 running **EngineX-OS (5.3.0.5 r2)** connected to the same Wi-Fi network as your computer.

1. **Download & extract:**
   Download **`PRIME4-G2-XDJ-AZ-UI.zip`** from the [Releases](https://github.com) page and unzip it on your computer.
2. **Find your console's IP address:**
   On your PRIME 4 G2, open **Control Center -> Settings -> Wi-Fi** (or **About**) and note its IP address (e.g. `192.168.0.214`).
3. **Copy & install via Terminal (macOS / Linux / Windows PowerShell):**
   Open your Terminal where you extracted the folder and run:
   ```bash
   scp -r PRIME4-G2-XDJ-AZ-UI root@192.168.0.214:/tmp/
   ssh root@192.168.0.214 "cd /tmp/PRIME4-G2-XDJ-AZ-UI && chmod +x install.sh && ./install.sh"
   ```
   *(Replace `192.168.0.214` with your deck's IP address; the default EngineX-OS SSH password is usually `enginex` or blank).*
4. **Done!** Engine OS will automatically restart with the **AlphaTheta XDJ-AZ** UI and **Classic CDJ Blue Waveform** mode selectable from the Control Center.

### 🔄 Rollback / Uninstall (Anytime)
An automatic backup is created before installation. To restore the previous UI:
```bash
ssh root@192.168.0.214 "/tmp/PRIME4-G2-XDJ-AZ-UI/uninstall.sh"
```
