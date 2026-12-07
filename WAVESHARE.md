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

GPIO changes cannot fix that. Flash the 4 MB image from the release below,
or rebuild with this profile.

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

## Download

The merged image for this pinout is
[c5vrx5-waveshare-4mb.bin](https://github.com/jasonsuryadinata/C5VRX/releases/tag/waveshare-4mb-1)
on the `waveshare-4mb-1` release. Flash it at offset **0x0** (bootloader,
partition table, and app together). The [official flasher](https://twotoz.github.io/C5VRX/)
**Local File** tab does that. Do not flash an official C5VRX-5 build onto
this board.

Program and log over the USB-C port. GPIO11 and GPIO12 are DAC bits on this
image, so the UART0 header is not a serial console.

## Pinout

`main/transport.c` keeps the upstream DAC GPIOs
(`s_dac_gpio[] = {23, 24, 11, 12, 8, 9}`). On the Zero those numbers land on
test pads and header pins, not on XIAO D4–D9 silkscreen. The released `.bin`
matches this table. A swapped resistor pair gives a scrambled, banded picture.

| DAC bit | GPIO | Where to solder on the Zero | Resistor to the CVBS node |
| --- | ---: | --- | ---: |
| 0 (LSB) | 23 | test pad GPIO23 (not on the header) | 8.2 kΩ |
| 1 | 24 | test pad GPIO24 (not on the header) | 3.9 kΩ |
| 2 | 11 | header GPIO11 (UART0 TX) | 2.0 kΩ |
| 3 | 12 | header GPIO12 (UART0 RX) | 1.0 kΩ |
| 4 | 8 | header GPIO8 | 470 Ω |
| 5 (MSB) | 9 | header GPIO9 | 240 Ω |
| load | GND | any GND | 200 Ω from the node to GND |

```
GPIO23 test pad --[8.2k]--+
GPIO24 test pad --[3.9k]--+
GPIO11 header   --[2.0k]--+
GPIO12 header   --[1.0k]--+-----> CVBS (goggle / monitor video)
GPIO8  header   --[470R]--+   |
GPIO9  header   --[240R]--+ [200R]
                            |
GND ------------------------+-----> GND
```

IQ stays inside the chip. `main/rf.h` routes it on
`{1, 0, 25, 2, 27, 5, 3, 4}`. Do not solder those pads to the DAC.

| GPIO | On the Zero | Leave it |
| ---: | --- | --- |
| 0, 1, 2, 3, 4, 5 | header | open; internal IQ |
| 25 | test pad | open; internal IQ |
| 27 | WS2812 RGB LED | open; internal IQ, the LED can glow |
| 6, 7, 10 | header | free with this image. GPIO10 is the optional 40 MHz clock and GPIO7 takes DAC bit 2 only if EXPERIMENTAL > Clock Pin D10 is turned on; that option is off |
| 13, 14 | header, USB D− / D+ | open; USB-C console and flashing |
| 26 | onboard antenna switch | open for the ceramic antenna (board pull-down). High selects the IPEX-1 connector. This firmware does not drive GPIO26 |
| 28 | test pad, BOOT button | open; same BOOT role as on the XIAO |
| 16–22 | not broken out | flash straps; do not wire |

Header map for the six DAC bits: **8, 9, 11, 12**. The two LSB resistors go to the **GPIO23 and GPIO24 test pads**.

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
