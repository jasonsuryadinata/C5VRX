# C5VRX on Waveshare ESP32-C5-Zero (4 MB)

This tree adapts [C5VRX](https://github.com/Twotoz/C5VRX) by Twotoz and the
C5VRX contributors for the Waveshare **ESP32-C5-Zero** (`ESP32-C5-HF4`,
**4 MB flash**). Visit the [official C5VRX website](https://twotoz.github.io/C5VRX/)
for the original project and its Discord invite. This derivative is **not** an
official C5VRX release.

## Why the stock flasher reboots

The online C5VRX-5 image is built for **8 MB** flash:

```text
SPI Flash Size : 8MB
Detected size(4096k) smaller than the size in the binary image header(8192k)
assert failed: ... esp_flash_spi_init.c:654 (flash_ret == ESP_OK)
Rebooting...
```

GPIO changes cannot fix that. Rebuild with the 4 MB profile below.

## Flash / partitions

| Item | Stock main | Waveshare Zero |
| --- | --- | --- |
| Flash size | 8 MB | **4 MB** |
| `factory` | 3 MB | **2 MB** |
| `flightlog` | 1.5 MB | **~1.94 MB** (fills remaining flash) |

Files:

- `partitions_waveshare_4mb.csv`
- `sdkconfig.waveshare.defaults`
- `build-waveshare.ps1`

## DAC GPIO

Stock C5VRX-5 (XIAO) wiring in `main/transport.c`:

| Bit | GPIO | Waveshare Zero access |
| ---: | ---: | --- |
| 0 (LSB) | 23 | test pad |
| 1 | 24 | test pad |
| 2 | 11 | header (UART0 TX) |
| 3 | 12 | header (UART0 RX) |
| 4 | 8 | header |
| 5 (MSB) | 9 | header |

IQ routing stays internal (`rf.h`: `{1,0,25,2,27,5,3,4}`) — no external IQ
wires. GPIO27 is the onboard RGB LED and may glow (same as XIAO user LED).

If you already remapped DAC bits to other header pins, edit
`static const int s_dac_gpio[8]` in `main/transport.c` and keep those GPIOs
off the IQ set above, off USB (13/14), and off flash straps (16–22).

Resistors (same network as upstream README): 8.2k / 3.9k / 2.0k / 1.0k /
470R / 240R to the CVBS node, plus 200R load to GND.

## Build (ESP-IDF 6.0.2)

```powershell
# ESP-IDF 6.0.2 environment (eim, or the ESP-IDF PowerShell shortcut)
eim run "powershell -NoProfile -ExecutionPolicy Bypass -File build-waveshare.ps1" v6.0.2
python tools/flash.py COMx --build build-waveshare --check
```

Replace `COMx` with your port. Prefer `tools/flash.py` over `idf.py flash` on
a running receiver (see upstream README).

## First boot check

Serial should show `SPI Flash Size : 4MB` and **must not** print the
`Detected size(4096k) smaller than ... (8192k)` error.
