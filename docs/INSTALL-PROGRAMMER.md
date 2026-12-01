# Installing Open Dimmer with an SWD programmer

The alternative to the [two-wire install](INSTALL-ZDMS16-2.md), with no soldering: an SWD programmer
(e.g. ST-Link or a Raspberry Pi Pico) with its clip pressed onto the SWD pads of the **dimmer
chip** (PY32) installs Open Dimmer in one contact. The **Zigbee module** (ZTU) is the small
board with the antenna.

1. [Zigbee firmware](#1-zigbee-firmware) over the air, from Zigbee2MQTT.
2. [Set up the PC](#2-set-up-the-pc), once.
3. [Install](#3-install) with the programmer.
4. [Close and power on](#4-close-and-power-on).

> [!CAUTION]
> **Never on the mains.** The programmer powers the module: all mains wires stay disconnected
> throughout. An install that stopped before **DONE** can leave the dimmer blank: never connect
> such a module to the mains, run the install again instead.

> [!NOTE]
> Open Dimmer replaces the stock dimmer firmware for good. **Settings go back to defaults:**
> min 20 %, max 100 %, switch type toggle, power-on off. Note yours before you start.

## Before you start

- [ ] Zigbee2MQTT, with the dimmer paired
- [ ] an SWD programmer, a clip and a Linux PC, as below

### What you need

- **An SWD programmer** (also called a debug probe) with a 3.3 V output. Tested: Raspberry Pi Pico with
  [debugprobe](https://github.com/raspberrypi/debugprobe) (`PROBE=cmsis-dap`, the default).
  Untested but known to pyOCD: ST-Link V2 (`PROBE=stlink`), J-Link (`PROBE=jlink`, needs a
  separate 3.3 V supply).
- **A clip or pogo fixture** for the four CN2 pads (pitch most likely 2.0 mm). Wires held by
  hand make the contact unreliable.
- **A Linux PC** with Python 3.

## 1. Zigbee firmware

Do [step 1 of INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md#1-zigbee-firmware-over-the-air) first.

✅ `mcu_firmware` shows "Tuya (stock)".

## 2. Set up the PC

```
sudo apt install python3-venv git curl openocd unzip zip
mkdir -p ~/open-dimmer && cd ~/open-dimmer
git clone https://github.com/patapovich/open-dimmer fw
git clone https://github.com/IOsetting/py32f0-template
git -C py32f0-template checkout 009bdec7ed77c9b782a258c064c227e15ec19498
python3 -m venv .venv && .venv/bin/pip install pyocd==0.46.1
fw/tools/swd/make_opt_pack.sh "$PWD/py32f0-template" "$PWD/pack"
.venv/bin/pyocd list
```

✅ `pyocd list` shows the programmer. If not, add its udev rule. `openocd --version` prints a
version: the script attaches with OpenOCD and writes with pyOCD.

Set up earlier, when the script installed 2.2.6 only? Update the clone (`git -C fw pull`) and
run the `make_opt_pack.sh` line again: the pack now also covers the dimmer chip's hidden flash,
and the script asks for that.

## 3. Install

1. **Mains off:** disconnect all mains wires, then open the module.
2. **Make room:** bend the Zigbee module carefully aside to reach CN2. It does not need to be
   desoldered.
3. **Wire the clip to the programmer:**

   | CN2 pad | Signal | PY32 pin | Pico |
   |---|---|---|---|
   | 1 | **SWD** (SWDIO) | 2, PA13 | GP3 |
   | 2 | **SWC** (SWCLK) | 3, PA14 | GP2 |
   | 3 | **GND** | 1 | GND |
   | 4 | **VCC** 3.3 V | 20 | 3V3 OUT |

   ![The board: CN2 next to the PY32](img/board-cn2-elektroda.png)

   CN2 is the row of four pads next to the dimmer chip. The row at the board's edge (CN3) is the
   radio header, not for SWD.
4. **Start the install:**

   ```
   cd ~/open-dimmer/fw
   IMAGE=release FREQ=400000 tools/swd/install.sh
   ```

5. **When it beeps,** press the clip onto CN2 and hold it there until it says **DONE**
   (about half a minute).

The script downloads the newest release and checks it against the release's `SHA256SUMS`, then
removes the read protection (which erases the stock firmware), writes the bootloader and Open
Dimmer, reads them back and starts the firmware. On a module that already runs Open Dimmer it
only re-flashes and keeps the settings; that is also how a module installed with an earlier
version of this script (bootloader v2, Open Dimmer 2.2.6) gets bootloader v3 and the newest
release. `IMAGE=release:vX.Y.Z` picks a release.

> [!NOTE]
> From 2.2.8 the end of Open Dimmer lies in the dimmer chip's hidden flash: 12 KB above the
> 20 KB its maker guarantees ([BOOTLOADER.md](BOOTLOADER.md#18-the-hidden-flash-bootloader-v3)).
> The script writes that part first and reads it back. If a chip does not hold it, the script
> stops with the bootloader and the firmware on the chip untouched and names the way on:
> `IMAGE=release:v2.2.6`, the last release that needs no hidden flash. Such a module stays on
> 2.2.6.

> [!IMPORTANT]
> The step after `option bytes: protection off ...` has not run on a stock module yet. If no
> `after reload: OPTR=` line appears within 20 s, lift the clip and press it on again (the
> script waits 60 s); never earlier. If the script stops before **DONE**, run it again.

## 4. Close and power on

1. Take the clip off, bend the Zigbee module back, close the module, reconnect it and switch
   the mains on.
2. **Reconfigure** the device in Zigbee2MQTT.
3. Set your settings again. A push button needs switch type **momentary**.

✅ `mcu_firmware` shows "Open Dimmer". If not: switch the module off and on, wait ~30 s and
Reconfigure again.

## By hand

<details>
<summary>The same steps one by one (in <code>~/open-dimmer</code>)</summary>

1. **Read protection off** (erases the stock firmware): run `fw/tools/swd/rdp0_unlock.sh` and
   power-cycle the module's VCC while it tries to attach (90 s), then power-cycle it again.
   "No ACK" means no contact. Alternative: BOOT0 (PY32 pin 5) to 3.3 V before power-up,
   removed before closing.
2. **Brown-out reset** (recommended), then power-cycle (OPTR reads `0x...f9aa`):

   ```
   .venv/bin/pyocd load -t py32f002ax5 --pack pack/Puya.PY32F0xx_DFP.1.1.7-opt.pack -f 400000 \
     -O connect_mode=attach --base-address 0x1FFF0E80 fw/tools/swd/ob_bor25.bin
   ```

3. **Firmware:** `FREQ=400000 IMAGE=release fw/tools/swd/install.sh`. Your own build: without
   `IMAGE` the script takes `build/zdms16_py32.img` and `build-boot/boot.bin` of the clone
   (`make`); `IMAGE=<zdms16_py32.img> BOOT=<boot.bin>` names them, and `IMAGE=<file>` alone
   takes a full image (`zdms16_py32_full.bin`, which only an app of at most 14 KB has). It
   reads back and compares.

Never flash a `SIM=1` build to a module that goes back on the mains.

</details>

## Notes

- The bootloader written here installs every later update and stays on the module; it is
  written only over SWD. Health DP 136 reports its checksum; the release notes give the
  expected value.
- After three starts in a row that failed, the bootloader waits 30 s before each start and
  reinstalls the version the Zigbee firmware carries, if it fits: a bootloader v2 (written by
  this script when it installed 2.2.6) cannot take 2.2.8 or later, so such a module is repaired
  with this script, which gives it v3.
- Photos of the board and its pins: [HARDWARE.md](HARDWARE.md).
- Picture credits: the board picture is by divadiow
  ([elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html)), not
  covered by this repository's license.
