# The boards

What is inside the two tested dimmers: photos, parts and pins.

- [AVATTO ZDMS16-2](#avatto-zdms16-2): a Zigbee module and a dimmer chip, and both get new
  firmware.
- [Tuya TS110E](#tuya-ts110e-zh-z06) (`_TZ3210_3mpwqzuu`): a Zigbee module that gets new firmware
  and a dimmer chip that keeps its stock firmware.

Other AVATTO names, untested: [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md). Other
TS110E names, experimental: [INSTALL-TS110E-EXPERIMENTAL.md](INSTALL-TS110E-EXPERIMENTAL.md).

> [!CAUTION]
> **The boards are not isolated from the mains.** Disconnect all mains wires before you open a
> module, and never connect a programmer, a computer or an earthed oscilloscope while it is on
> the mains.

## AVATTO ZDMS16-2

The AVATTO ZDMS16-2 comes under three manufacturer names: `_TZE284_jtbgusdc`,
`_TZE204_jtbgusdc` and `_TZE204_o9gyszw2` (Zigbee model `TS0601`; Zigbee2MQTT shows all three as
AVATTO ZDMS16-2). All three are one board, **MK-WC1H16A-A V1.1 20230823**, and take the same
firmware and the same install ([INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md)). This section shows
the board and its pins, and what differs between the names from the factory.

### The board

- **Zigbee module:** Tuya ZTU (Telink TLSR8258) on the riser WF1, which plugs into a 5-pin
  header on the main board.
- **Dimmer chip (U4):** Puya **PY32F002A**, marking `PY32F002A / F15P6` and a lot code, TSSOP20.
- **CN2:** four SWD pads next to U4.
- Two factory jumper wires on the top side; on the bottom 8 × S3M (two bridges), the buck U1,
  Q3–Q5 and the terminals S2, S1, Nin, L1, Lin, L2.

| Top | Bottom |
|---|---|
| ![Top: terminals, ZTU, riser header](img/o9gyszw2-top.jpg) | ![Bottom: MK-WC1H16A-A V1.1](img/o9gyszw2-bottom.jpg) |

| U4 and CN2 | U4 marking |
|---|---|
| ![PY32F002A U4 and the CN2 SWD pads](img/o9gyszw2-py32-cn2.jpg) | ![PY32F002A F15P6, pin 1](img/o9gyszw2-py32-marking.jpg) |

The photos show a `_TZE204_o9gyszw2` module.

### Pins

The pin functions come from Open Dimmer's [`src/board.h`](../src/board.h) (read from the stock
dimmer firmware of the 1-channel dimmer's Wi-Fi version, see
[stock-firmware-analysis.md](stock-firmware-analysis.md)) and the PY32F002AF15P datasheet.

![PY32F002AF15P6 pinout on the ZDMS16-2](img/zdms16-2-py32-pinout.png)

CN2, the SWD pads next to U4:

| CN2 pad | Signal |
|---|---|
| 1 (square) | SWD (PA13) |
| 2 | SWC (PA14) |
| 3 | GND |
| 4 | VCC |

The riser header of the Zigbee module (pin 1 is the end away from the button, top view):

| Riser header pin | Signal |
|---|---|
| 1 | TX (ZTU B1 → PY32 PA3) |
| 2 | RX (ZTU B7 ← PY32 PA2) |
| 3 | NC |
| 4 | VCC |
| 5 | GND |

The Zigbee module's pads from the front. The two-wire install uses D3 and D7
([INSTALL-ZDMS16-2.md, step 2](INSTALL-ZDMS16-2.md#2-solder-two-wires)); SWS and RST are for
[reading the Zigbee module's flash](#reading-the-zigbee-modules-flash).

![ZTU pads, with the wiring of a flash read over SWS](img/o9gyszw2-ztu-pads-dump.jpg)

### What differs between the names

| | `_TZE284_jtbgusdc` | `_TZE204_jtbgusdc` | `_TZE204_o9gyszw2` |
|---|---|---|---|
| Stock Zigbee firmware | 1.0.14 (`appVersion` 78) | 1.0.10 (`appVersion` 74) | 1.0.10 (`appVersion` 74) |
| Stock dimmer firmware | 1.0.7 | 1.0.7 | 1.0.13 |
| Dimmer chip read protection | on (RDP 1) | on (RDP 1) | **off** (RDP 0) |

This is what the modules converted so far had; another module of a name may differ.

- **The install takes both kinds of chip.** It lifts the read protection, which erases the whole
  chip, or erases the pages of an unprotected one. Either way the stock dimmer firmware is gone
  for good.
- **An unprotected chip can be read first.** Its stock firmware comes out over SWD (CN2)
  before anything is written. The details of that chip:
  [stock-firmware-analysis.md](stock-firmware-analysis.md#a-factory-py32-without-read-protection-_tze204_o9gyszw2-2026-11-22).
- After the conversion every module reports the same name. `factory_identity`
  ([FEATURES.md](FEATURES.md)) shows what a module was from the factory.

### Reading the Zigbee module's flash

The ZTU's single-wire debug pad (SWS) reads its whole 1 MB flash. Do it before the conversion to
keep a copy of the stock Zigbee firmware. The scripts and the wiring:
[tools/sws](../tools/sws/README.md). On this board:

- **Mains off**, all mains wires disconnected.
- SWS is the 4th pad from the antenna end on the D3/D7 edge (picture above). Only this pad needs
  a soldered wire. RST is on the opposite edge and not on the riser.
- Power comes from the riser header: 3.3 V on pin 4, GND on pin 5. That powers the main board
  too, so the 3.3 V source must supply the whole board (the 3.3 V output of a CP2102 adapter
  could not).
- The file holds the Zigbee module's network key: do not publish it.

## Tuya TS110E (ZH-Z06)

The tested TS110E pairs as `_TZ3210_3mpwqzuu` (Zigbee model `TS110E`; Zigbee2MQTT lists it as
`TS110E_2gang_2`): a 2-channel dimmer of the ZH-Z06 board family. Its install opens nothing
([INSTALL-TS110E.md](INSTALL-TS110E.md)). This section is for comparing another TS110E with the
tested one ([INSTALL-TS110E-EXPERIMENTAL.md](INSTALL-TS110E-EXPERIMENTAL.md) asks for photos)
and for work on the firmware.

### Three boards

| Board | Marking | On it |
|---|---|---|
| Zigbee module on a carrier | carrier **M1**, module **ZT3L** (Tuya, Telink TLSR8258) | the radio. It also reads the wall switches and the module button and drives the LED |
| Controller board | **ZH-Z06-B** | the dimmer chip U1 (20 pins, TSSOP, between the boards), the module button, the coil and capacitors of the power supply |
| Power board | **ZH-Z06 REV:B** | the terminals S2, S1, N, L1, L, L2, four S3M diodes, Q2 and the rest of the output stage |

| Top | Power board, bottom | Side |
|---|---|---|
| ![Top: terminals, the M1 carrier with the ZT3L](img/ts110e-top.jpg) | ![Bottom: ZH-Z06 REV:B, terminals S2 S1 N L1 L L2](img/ts110e-power-board.jpg) | ![Side: ZH-Z06-B with U1 and the button, between the carrier and the power board](img/ts110e-side.jpg) |

The photos show a `_TZ3210_3mpwqzuu` module. The label on the ZT3L is blurred.

**The dimmer chip** is taken to be an HK32F030M. On the opened module it sits between the
boards and its marking has not been read. The Wi-Fi version of this board (ZH-Z06-A) has an
HK32F030MF4P6 ([Tasmota discussion #14506](https://github.com/arendst/Tasmota/discussions/14506)),
and the stock Zigbee firmware sends the same level frames as the Wi-Fi versions do
(`FF 55 <channel> <level 1> <level 2> <ramp, 2 bytes> 0A`).

### How the parts work together

- The dimmer chip keeps its stock firmware and does the phase control. It only listens: the
  Zigbee module sends it level frames over a one-way UART (9600 8N1), one channel per frame,
  with a level 0..255 and a ramp. The dimmer chip never answers.
- The wall switch inputs S1 and S2, the module button and the LED are on the Zigbee module's
  pins, not on the dimmer chip.
- So this project's Zigbee firmware does everything itself: the fades, curves, holds and switch
  handling that Open Dimmer does on the ZDMS16-2. The dimmer chip only gets plain levels. That
  is why the install is one update over the air, with nothing to solder.
- The frames, and what is still to be checked on hardware: the Zigbee firmware's
  [ts110e_hk_protocol.md](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e_hk_protocol.md).

### The ZT3L's pins

| Function | ZT3L pin | Notes |
|---|---|---|
| UART TX to the dimmer chip | B1 (pin 16) | 9600 8N1 |
| UART RX | B7 (pin 15) | unused: the dimmer chip never answers |
| Wall switch S1 | B4 (pin 13) | closes to ground, with a pull-up |
| Wall switch S2 | C0 (pin 10) | closes to ground, with a pull-up |
| Module button | C3 (pin 6) | with a pull-up |
| LED | C2 (pin 7) | lit with the pin high |
| SWS | pin 17 | for [reading the flash](#reading-the-zt3ls-flash) |

B1, C3 and C2 were read from the stock Zigbee firmware. B4 and C0 were found on modules with a
wall switch connected. The four pins S1, S2, button and LED are the `HK` token of
`device_config` (`HKB4C0C3C2`).

### What this hardware cannot do

- The Zigbee module has no link to update or read the dimmer chip: no Open Dimmer, no health
  report and no temperature from it.
- The dimmer chip takes 255 levels, so the lowest levels and the slow zones can show steps.
- Whether the output cuts the leading or the trailing edge has not been measured. Q2 on the
  power board looks like a MOSFET, which would mean trailing edge.

### Reading the ZT3L's flash

This has been done: the whole 1 MB flash of a stock `_TZ3210_3mpwqzuu` module was read over the
ZT3L's single-wire debug pin (SWS), and its bootloader and app came back with a valid CRC. The
scripts and the probe: [tools/sws](../tools/sws/README.md). On this board:

- **Mains off**, all mains wires disconnected.
- SWS is the ZT3L's pin 17: the probe's UART TX through a 1 kΩ resistor, its UART RX straight to
  the same point. Nothing else may be on that point: with the module's TXD connected to it, the
  read gave errors.
- RST is the ZT3L's pin 1: touch it to GND while the script starts.
- Power comes from the probe: 3.3 V to the carrier's hole J3 and GND to J2 (probe pins fit the
  holes). Check with a meter first: J3 connects to the ZT3L's pin 8, J2 to its pin 9.
- Connect the power once and leave it on. The board's 470 µF capacitor can reset the probe at
  switch-on, and the stock firmware leaves its network after several quick power cycles.

No stock image of this model is public: a dump made before the conversion, written back with a
wired flash, is the only way back to the stock firmware. The file holds the Zigbee module's
keys: do not publish it.
