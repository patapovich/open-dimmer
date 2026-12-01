# AVATTO ZDMS16-1 and other untested ZDMS16 names

No module of these names has been converted yet. By the evidence so far they are the tested
ZDMS16-2's board with the same code in the dimmer chip
([why it should work](#why-it-should-work)), and with this project's OTA index and converter
set, Zigbee2MQTT offers them the update like a tested dimmer.
**One report that it worked makes a name a tested one:** if you have such a module, please
[try it](#try-it) and tell us how it went.

| Module | Manufacturer names (Zigbee model `TS0601`) | Channels | Image |
|---|---|---|---|
| AVATTO ZDMS16-1 (box label ZDMS16-Y1) | `_TZE284_nqqylykc`, `_TZE204_nqqylykc`, `_TZE204_5cuocqty`, `_TZE204_huu3td85`, `_TZE284_huu3td85`, `_TZE204_2cyb66xl` | 1 | its own: one light, Zigbee model `TS0601-ZDMS16-1` after the conversion |
| AVATTO ZDMS16-2 under another name | `_TZE204_fjms2pi9`, `_TZE284_fjms2pi9` | 2 | the ZDMS16-2's |

The manufacturer name is on the device's **About** tab in Zigbee2MQTT (**Zigbee
Manufacturer**), only after pairing: one box label comes with several names. Zigbee2MQTT gives
each image only to its own names. The three tested ZDMS16-2 names are in
[INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md).

> [!WARNING]
> **Untested, at your own risk.** There is no way back to the stock firmware over the air. A
> module that turns out to be different may need a wired flash, or stay unusable.

## Not offered

Zigbee2MQTT shows no update for these names. Do not convert them:

| Names | Why |
|---|---|
| `_TZE28C1000000_*` (any ZDMS16, also the Nova Digital MS-DM-ZB / MS-DM-ZB-2) | A newer Tuya Zigbee stack (`appVersion` 99, "sdk:3.0.18"). Its OTA client and flash layout are unknown: a converted image could leave the module dead. |
| `_TZE204_tgdnh7pw` (ZDMS16-US-W1), `_TZE204_sdykkwsu` (ZDMS16-US-W2) | US wall dimmers with their own buttons: another board. Zigbee2MQTT shows the first one as a ZDMS16-1. |

## Why it should work

The 1-channel and the 2-channel dimmer share one board and the same dimmer chip code, and the
Zigbee module runs Tuya's generic firmware.

![A 1-channel board: the ZDMS16-2's main board and dimmer chip, Q2 not fitted](img/board-cn2-elektroda.png)

*The Wi-Fi version of the 1-channel dimmer (DMS16-W1), "the Wi-Fi twin" below: the ZDMS16-2's
PY32F002A (U4) and CN2 pads, Q1 fitted, the pads of Q2 empty. Picture by divadiow
([elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html)), not covered
by this repository's license.*

| Read from | What it shows |
|---|---|
| The Wi-Fi twin's board (picture above) | The ZDMS16-2's main board `MK-WC1H16A-A V1.1 20230823`, dimmer chip, CN2 pads and Zigbee module header. Only the second MOSFET (Q2) is left out. |
| The Wi-Fi twin's stock dimmer firmware, a public dump [taken apart](stock-firmware-analysis.md#the-wifi-firmware-is-a-1-channel-build-2026-11-17) for Open Dimmer | A 1-channel build of 2-channel code, with the ZDMS16-1's datapoints (1 to 6 and 14). Open Dimmer's pin map was read from it and runs on the ZDMS16-2: both channel counts use the same pins. |
| A ZDMS16-2's stock dimmer firmware, [read](stock-firmware-analysis.md#a-factory-py32-without-read-protection-_tze204_o9gyszw2-2026-11-22) from a `_TZE204_o9gyszw2` module | The same code built for two channels. It reports the product key `o9gyszw2`: a manufacturer name is the Zigbee firmware's prefix plus that key, so another name is another build of the dimmer firmware, not another board. |
| The Zigbee flash of a stock `_TZE284_jtbgusdc` | Tuya's generic `TL_common_link` 1.0.14, byte for byte the public image that also runs relays and switch panels. `appVersion` is its version: 78 = 1.0.14, 74 = 1.0.10. |
| Device entries in Zigbee2MQTT issues ([#24946](https://github.com/Koenkk/zigbee2mqtt/issues/24946), [#24822](https://github.com/Koenkk/zigbee2mqtt/issues/24822), [#28000](https://github.com/Koenkk/zigbee2mqtt/issues/28000), [#29527](https://github.com/Koenkk/zigbee2mqtt/issues/29527)) | `_TZE204_nqqylykc`, `_TZE204_5cuocqty` and `_TZE284_nqqylykc` show what the ZDMS16-2 modules showed before their conversion: a Telink address, manufacturer 4417, `appVersion` 74 or 78, endpoints 1 and 242. The same Zigbee firmware, so the same OTA client. |
| [zigbee-herdsman-converters](https://github.com/Koenkk/zigbee-herdsman-converters/blob/master/src/devices/avatto.ts) | The ZDMS16-1 has the datapoints of the ZDMS16-2's first channel, the `fjms2pi9` names those of both channels. |
| A ZDMS16-1 owner ([tuya-zigbee-switch #387](https://github.com/romasku/tuya-zigbee-switch/issues/387)) | The Zigbee 1-channel module is the 2-channel board without the second channel's parts, with the same 5-pin Zigbee module. |

What a report would settle:

- No Zigbee ZDMS16-1 has been opened or converted for this project. Its board is known from the
  Wi-Fi twin and from one owner's words.
- `fjms2pi9`, `huu3td85` and `2cyb66xl` are known from zigbee-herdsman-converters only: no
  device entry of them has been seen.
- The Zigbee module's flash size. The firmware needs 1 MB. Every ZDMS16-2 seen so far has it,
  but nothing in Zigbee2MQTT shows it beforehand. On a 512 KB module the firmware would hang at
  its first start-up, and only a wired flash could bring the module back.

## Try it

The conversion is one update over the air. The module stays closed, and the dimmer chip keeps
its stock firmware: the light and the wall switch work as before.
[Open Dimmer](#then-open-dimmer) is a separate step afterwards.

### 1. Check

All read-only, in Zigbee2MQTT. If a check fails: stop.

1. The **About** tab shows the Zigbee model `TS0601` and one of the manufacturer names above.
2. The **IEEE address** starts with `0xa4c138` (Telink).
3. The device's line in `database.db` (Zigbee2MQTT data directory) shows `"manufId":4417`, an
   `"appVersion"` from 74 to 78 (seen so far: 74 and 78) and endpoints `1` and `242`.
   `appVersion` 99 is the newer Tuya firmware ([Not offered](#not-offered)).

### 2. Convert

> [!IMPORTANT]
> With the OTA index and the converter set, Zigbee2MQTT and Home Assistant show this conversion
> as an ordinary update for every module of these names in the network. The offer goes only to
> a stock Zigbee firmware 1.0.10 to 1.0.14 (`appVersion` 74 to 78; converted so far, on
> ZDMS16-2 modules: 74 and 78). Zigbee2MQTT 2.8 or newer shows a warning in its update dialog;
> older versions and Home Assistant do not. Start the update only on the module you mean to
> convert.

**A ZDMS16-1 used in Home Assistant:** the stock definition names no endpoint, the converted
one names the light `dimmer`. Expect new entity ids (with `_dimmer`, e.g. `light.hall_dimmer`),
and update your automations and dashboards afterwards.

1. Follow step 1 of the ZDMS16-2 guide,
   [Zigbee firmware over the air](INSTALL-ZDMS16-2.md#1-zigbee-firmware-over-the-air): the OTA
   index and converter, restart, update, wait. Its power-cut caution holds here too.
2. When Zigbee2MQTT shows the Zigbee model `TS0601-ZDMS16-1` (a `fjms2pi9` module:
   `TS0601-ZDMS16-2`) and the build `1.2.0-…`: **Interview**, then **Reconfigure** the device.

✅ `mcu_firmware` shows "Tuya (stock)", and the light works from Zigbee2MQTT and from the wall
switch.

On a ZDMS16-1 the wall switch is endpoint 2, for bindings
([FEATURES.md](FEATURES.md#direct-control-bindings) gives 3 and 4: those are the ZDMS16-2's).

### 3. Report

Fill in the
[board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml),
also when everything just worked: that report is what makes the name a tested one.

- the module, its manufacturer name and `appVersion` (from `database.db`);
- what happened: the OTA (Zigbee2MQTT log), the Zigbee model and build afterwards, whether the
  light and the wall switch work, and the `mcu_firmware` and `mcu_version` text;
- the [flash size check](UPDATING.md#flash-size-check) of the converted module;
- if you open the module (all mains wires disconnected): photos of both sides of the main board
  (the dimmer chip's marking, CN2, the Q2 pads) and of the Zigbee module. Photos alone are
  worth a report.

Do not post `coordinator_backup.json` or your network key.

## Then Open Dimmer

Untested on these names as well. Run the converted module on its stock dimmer firmware first.

> [!CAUTION]
> **Mains voltage.** The board is not isolated from the mains. Disconnect all mains wires before
> you open the module, and close it before you reconnect them.

- **A `fjms2pi9` module** is a ZDMS16-2: go on with
  [steps 2 and 3 of its guide](INSTALL-ZDMS16-2.md#2-solder-two-wires).
- **A ZDMS16-1** follows the same steps 2 and 3: two wires from the Zigbee module's D3 and D7
  to the CN2 pads. First compare the opened module with the
  [ZDMS16-2 photos](HARDWARE.md#the-board): the PY32F002A marking on the dimmer chip and the
  CN2 pads.
  - Open Dimmer drives two channels. Without Q2 the second output goes nowhere, and the module
    shows channel 1 only. The module button switches both: if a press leaves the hidden channel
    2 on, the module LED stays lit with the lamp off, and the next press may only switch channel
    2 off (press again).
- The install checks that the dimmer chip is a PY32F002A and stops for any other. It erases the
  stock dimmer firmware for good, read-protected or not.

## Back to stock

There is no way back over the air. The stock Zigbee firmware is public (Tuya's
`TL_common_link`), but the module's own Tuya configuration is not: a restore would need a wired
flash, and nobody has tried one.
