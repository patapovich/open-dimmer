# The ZDMS16-2 board

The AVATTO ZDMS16-2 comes under three manufacturer names: `_TZE284_jtbgusdc`,
`_TZE204_jtbgusdc` and `_TZE204_o9gyszw2` (Zigbee model `TS0601`; Zigbee2MQTT shows all three as
AVATTO ZDMS16-2). All three are one board, **MK-WC1H16A-A V1.1 20230823**, and take the same
firmware and the same install ([INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md)). This page shows the
board and its pins, and what differs between the names from the factory.

Other AVATTO names, untested: [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md). The Tuya
TS110E is another board: [INSTALL-TS110E.md](INSTALL-TS110E.md).

> [!CAUTION]
> **The board is not isolated from the mains.** Disconnect the mains before opening the module,
> and never connect a programmer, a computer or an earthed oscilloscope while it is on the mains.

## The board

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

## Pins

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

## What differs between the names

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

## Reading the Zigbee module's flash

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
