# Ultimate Ubuntu Revival

A hardware-aware performance, thermal, ZRAM, and Wi-Fi optimizer designed to breathe new life into older laptops, MacBooks, and rescued PCs running Ubuntu 26.04+—the final piece of **The Ultimate Ubuntu Suite**.

![Preview](UUR_Preview3.png)

## Features
- **Memory & Swap Boost (ZRAM):** Configures `zstd`-compressed RAM swap (`zram-tools`) alongside tuned `vm.swappiness` and `vm.vfs_cache_pressure` parameters so 4GB–8GB machines stay responsive under load.
- **Thermal, Battery & MacBook/Laptop Tuning:** Auto-detects laptop chassis and Apple Mac hardware to configure `thermald`, `tlp`, and `mbpfan` thermal fan curves, plus disables aggressive NetworkManager Wi-Fi power saving (`wifi.powersave = 2`) to eliminate older Broadcom/Intel wireless drop-offs.
- **SSD Longevity & Storage Optimization:** Enables weekly `fstrim.timer` maintenance and offers optional RAM-backed `/tmp` (`tmpfs`) on 8GB+ systems to reduce unnecessary SSD writes.
- **Desktop Snappiness & Legacy Media Toggles:** Plain-English toggles to disable GNOME window animations, install legacy/modern VA-API hardware video decoding drivers (`i965-va-driver`, `intel-media-va-driver`, `mesa-va-drivers`), and trim background file indexers and crash reporters.
- **Hardware & Bottleneck Inspector:** Read-only diagnostic screen displaying CPU specs, ZRAM compression status, drive types (`SSD` vs. `HDD`), battery health, and live CPU temperatures.

## Installation & Quick Start

### Option 1: Instant Run (No Download Needed)
Run directly in your terminal to tune an older rig:
```bash
bash <(wget -qO- [https://raw.githubusercontent.com/kintaris3/Ultimate-Ubuntu-Revival/main/ultimate-revival.sh](https://raw.githubusercontent.com/kintaris3/Ultimate-Ubuntu-Revival/main/ultimate-revival.sh))
```

### Option 2: Install as a Desktop App (`.deb`)
```bash
wget [https://github.com/kintaris3/Ultimate-Ubuntu-Revival/releases/download/v1.0/UURevival_v1.0.zip](https://github.com/kintaris3/Ultimate-Ubuntu-Revival/releases/download/v1.0/UURevival_v1.0.zip) && unzip UURevival_v1.0.zip && sudo apt install ./UURevival_v1.0/ultimate-ubuntu-revival_1.0_all.deb
```

### Option 3: Manual Download
1. Download `UURevival_v1.0.zip` from the [Releases](https://github.com/kintaris3/Ultimate-Ubuntu-Revival/releases) page.
2. Right-click `UURevival_v1.0.zip` and select **Extract Here**.
3. Open the `UURevival_v1.0` folder and double-click `ultimate-ubuntu-revival_1.0_all.deb` to install via App Center, or run `sudo apt install ./UURevival_v1.0/ultimate-ubuntu-revival_1.0_all.deb`.
4. Press the **Super** key and launch **Ultimate Ubuntu Revival**.

## The Complete Ultimate Ubuntu Suite
- [Ultimate Ubuntu Kickstart](https://github.com/kintaris3/Ultimate-Ubuntu-Kickstart) — Day-1 post-install setup & debloater
- [Ultimate Ubuntu Updater](https://github.com/kintaris3/Ultimate-Ubuntu-Updater) — One-click APT, Flatpak, & Snap maintenance
- [Ultimate Ubuntu Rescue](https://github.com/kintaris3/Ultimate-Ubuntu-Rescue) — System repair, space recovery, & hardware diagnostics
- [Ultimate Ubuntu Backup](https://github.com/kintaris3/Ultimate-Ubuntu-Backup) — System snapshots, personal backups, & migration cloning
- [Ultimate Ubuntu Retro](https://github.com/kintaris3/Ultimate-Ubuntu-Retro) — Hardware-aware emulation & controller configurator
- [Ultimate Ubuntu Revival](https://github.com/kintaris3/Ultimate-Ubuntu-Revival) — Thermal, ZRAM, Wi-Fi, & performance optimizer for older hardware
