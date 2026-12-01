# Other AVATTO ZDMS16 boards (untested)

The fork's Zigbee firmware and Open Dimmer are tested on the AVATTO ZDMS16-2. The same OTA index
also offers the conversion to the Tuya names on this page. They are most likely the same
hardware, but **no unit of these names has been converted yet**. This page says what is known,
what is not, and what to check before you try.

> [!WARNING]
> **Untested: at your own risk.** There is **no way back** to the stock firmware over the air.
> A board that turns out to be different may need a wired flash, or may stay unusable.

> [!IMPORTANT]
> **The offer comes by itself.** With the fork's converter, Zigbee2MQTT and Home Assistant show
> the conversion as an ordinary firmware update for every module of these names in your network,
> also when you installed the converter for a ZDMS16-2. Zigbee2MQTT 2.8 or newer shows the
> update's warning text (release notes) in its update dialog; older versions only log it, and
> Home Assistant never shows it. Do the [checks](#before-you-try) first.

> [!WARNING]
> **Mains voltage.** The low-voltage side is not isolated from the mains. Disconnect all mains
> wires before you open the module, and close it before you reconnect them.

## Contents

- [The boards](#the-boards)
- [Not offered](#not-offered)
- [Why these may work](#why-these-may-work)
- [What is not known](#what-is-not-known)
- [Before you try](#before-you-try)
- [Converting](#converting)
- [Open Dimmer on a ZDMS16-1](#open-dimmer-on-a-zdms16-1)
- [Back to stock](#back-to-stock)
- [Reports](#reports)

## The boards

| Board | Tuya names (model `TS0601`) | Channels | Image | Status |
|---|---|---|---|---|
| AVATTO ZDMS16-2 | `_TZE284_jtbgusdc`, `_TZE204_jtbgusdc`, `_TZE204_o9gyszw2` | 2 | ZDMS16-2 | supported: see the [README](../README.md#supported-dimmers) |
| AVATTO ZDMS16-2 | `_TZE204_fjms2pi9`, `_TZE284_fjms2pi9` | 2 | ZDMS16-2 (the same file) | **untested** |
| AVATTO ZDMS16-1 (box label ZDMS16-Y1) | `_TZE284_nqqylykc`, `_TZE204_nqqylykc`, `_TZE204_5cuocqty`, `_TZE204_huu3td85`, `_TZE284_huu3td85`, `_TZE204_2cyb66xl` | 1 | ZDMS16-1 | **untested** |

- The ZDMS16-1 has its own image: one light (`DM1`), model `TS0601-ZDMS16-1` after the
  conversion, with Open Dimmer's settings for that one channel.
- Zigbee2MQTT offers each image only to its own names. A 1-channel name never gets the 2-channel
  image, nor the other way round.
- For these untested names the conversion has an entry of its own in the OTA index: with a
  warning as its release notes, and only for a stock Zigbee firmware version 74..78 (1.0.10 to
  1.0.14, the versions converted on ZDMS16-2 modules). A module on an older or newer stock
  firmware gets no offer. The version alone does not prove the firmware: do the checks.
- The Tuya name shows only after pairing. One box label can come with several names, so the
  name cannot be chosen when buying.

## Not offered

Zigbee2MQTT shows no update for these names:

| Names | Why |
|---|---|
| `_TZE28C1000000_*` (any ZDMS16, also the Nova Digital MS-DM-ZB / MS-DM-ZB-2) | A newer Tuya Zigbee stack (`appVersion` 99, "sdk:3.0.18"). Its OTA client and flash layout are unknown, so a converted image could leave the module dead. |
| `_TZE204_tgdnh7pw` (ZDMS16-US-W1), `_TZE204_sdykkwsu` (ZDMS16-US-W2) | US wall dimmers with their own buttons: another board. zigbee-herdsman-converters lists the first one as a ZDMS16-1. |

## Why these may work

- **The Zigbee module's firmware is generic.** The ZTU of a stock `_TZE284_jtbgusdc` runs Tuya's
  `TL_common_link` firmware: its app is byte for byte the public `TL_common_link` 1.0.14 image,
  which Tuya also ships for relays and switch panels. `appVersion` is that firmware's version:
  78 = 1.0.14, 74 = 1.0.10 (the `_TZE204_o9gyszw2` module reports 74 and 1.0.10). The ZDMS16-1
  names seen in Zigbee2MQTT databases report the same: `_TZE204_nqqylykc` and `_TZE204_5cuocqty`
  74, `_TZE284_nqqylykc` 78. So they very likely have the same OTA client as the converted
  ZDMS16-2 modules (manufacturer 4417, image type 54179). For the other names this is inferred
  from their prefix.
- **The Tuya name probably comes from the dimming MCU.** The flash of one stock `_TZE284_` module
  shows the name as a prefix of the Zigbee firmware plus the product key that the dimming MCU
  reports (not shown for `_TZE204_`, where the prefix is inferred). Two names on the same box
  would then be two builds of the MCU firmware, not two boards.
- **The same datapoints.** zigbee-herdsman-converters drives the ZDMS16-1 with the datapoints of
  the ZDMS16-2's first channel (on/off 1, level 2, min 3, switch type 4, max 5, countdown 6,
  power-on 14).
- **The same board.** A ZDMS16-1 owner reports the same PCB as the 2-channel module without the
  second channel's parts, with the same 5-pin Zigbee module
  ([tuya-zigbee-switch #387](https://github.com/romasku/tuya-zigbee-switch/issues/387)).

## What is not known

- **The ZDMS16-1's dimming MCU.** Expected: a Puya PY32F002A, as on the ZDMS16-2 and on the Wi-Fi
  1-channel DMS16-W1. No photo of its marking has been posted.
- Whether the second channel's parts (MOSFET Q2) are missing on the ZDMS16-1, and its MCU's read
  protection (RDP) level.
- How its factory MCU treats the second channel's datapoints (7..12). The Wi-Fi 1-channel firmware
  takes them as channel 1. The ZDMS16-1 image has one channel and never sends them.
- The `fjms2pi9`, `huu3td85` and `2cyb66xl` names are known from zigbee-herdsman-converters only;
  no Zigbee2MQTT database entry of them has been seen.
- **The Zigbee module's flash size.** From 1.2.0 the firmware uses a 1 MB flash layout, and the
  boards on this page get that build at once. Every ZDMS16-2 module opened so far has 1 MB of
  flash. On a module with 512 KB the converted firmware does not start, and only a wired flash
  brings the module back. Nothing in Zigbee2MQTT shows the flash size.

## Before you try

All read-only, from Zigbee2MQTT:

1. The device page shows model `TS0601` and one of the names in [the boards](#the-boards).
2. The **IEEE address** starts with `0xa4c138` (Telink). Any other start: stop.
3. The device's line in `database.db` (Zigbee2MQTT data directory) shows `"manufId":4417`,
   `"appVersion":74` or `78`, and endpoints `1` and `242`. `appVersion` 99: stop.
4. Accept that the conversion is one-way ([back to stock](#back-to-stock)).

## Converting

The same as step 1 of the [install guide](INSTALL-ZDMS16-2.md#1-zigbee-firmware-over-the-air): the fork's
OTA index and converter, restart, update, wait. Then:

- When Zigbee2MQTT shows the model `TS0601-ZDMS16-1` (or `TS0601-ZDMS16-2`) and the build
  `1.2.0-…`: **Interview**, then **Reconfigure** the device.
- If the module is still missing after ~10 minutes: Permit join (it then joins as a new device).
- ✅ `mcu_firmware` shows "Tuya (stock)". The light works from Zigbee2MQTT and from the wall
  switch, with the factory dimming firmware.
- **ZDMS16-1 and Home Assistant:** the stock definition names no endpoint, the converted one
  names the light `dimmer`. Expect new entity ids (with `_dimmer`, e.g. `light.hall_dimmer`)
  and update automations and dashboards. Endpoint 2 is the wall switch, for bindings
  ([FEATURES.md](FEATURES.md) gives 3 and 4: those are the ZDMS16-2's).
- If the light does not answer after the conversion: [report it](#reports) with the
  Zigbee2MQTT log.

## Open Dimmer on a ZDMS16-1

Untested. Run the converted module with its factory dimming firmware first, and only then think
of Open Dimmer.

- The install is the same: two wires from the Zigbee module's D3 and D7 to the CN2 pads
  ([install guide, step 2](INSTALL-ZDMS16-2.md#2-solder-two-wires)). Open the module and compare it with
  the [ZDMS16-2 photos](HARDWARE.md#the-board) first: the CN2 pads, the PY32F002A marking,
  and the empty Q2 pads.
- The install checks the dimmer chip's identity (PY32F002A) and stops for any other chip.
- It **erases the factory dimming firmware** for good. A read-protected factory chip cannot be
  read out first.
- Open Dimmer always drives two channels. On a board without Q2 the second output goes nowhere,
  and the module shows channel 1 only.
- The module button switches both channels, the hidden one too: if a press leaves channel 2 on,
  the module LED stays lit with the lamp off, and the next press may only switch channel 2 off
  (press again).

## Back to stock

There is no OTA way back. The factory Zigbee firmware is public (Tuya's `TL_common_link`), but
the module's own Tuya configuration is not. A restore would need a wired flash, and nobody has
tried one.

## Reports

Reports turn these boards into tested ones. Please fill in the
[board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml)
with:

- the board, its Tuya name and `appVersion` (from `database.db`);
- photos of both sides of the main board (the MCU marking, CN2, the Q2 pads) and of the Zigbee
  module;
- what happened: the OTA (Zigbee2MQTT log), the model and build afterwards, whether the light and
  the wall switch work, and the `mcu_firmware` and `mcu_version` text;
- the flash size check of the converted module ("Flash size check" in
  [UPDATING.md](UPDATING.md#two-updates-to-120)).

Do not post `coordinator_backup.json` or your network key.
