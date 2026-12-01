# Installing on an experimental TS110E name

For TS110E dimmer modules whose Tuya name is **not** `_TZ3210_3mpwqzuu`. The fork builds images
for the names below, but **no unit of any of them has been converted or opened**. They get the
update only from an index you choose yourself.

> [!WARNING]
> **Experimental: at your own risk.** The conversion is one-way over the air. If the board is not
> what the image assumes, the light can stay dark and the wall switches can be dead or swapped,
> and nothing reports an error. Only a wired flash could take a unit back: of a dump made before
> the conversion or, for the "klt" names, of Tuya's public stock image (nobody has tried that).

The tested TS110E has a guide of its own: [INSTALL-TS110E.md](INSTALL-TS110E.md). Untested AVATTO
names (ZDMS16-1 and others): [other-boards.md](other-boards.md).

## The names

| Tuya name | Sold as | Channels | Stock `appVersion` | Reports after the conversion |
|---|---|---|---|---|
| `_TZ3210_tkkb1ym8` | QA QADZ2 | 2 | 64 | `TS110E-ZH-Z06` |
| `_TZ3210_jl1jvahv` | EKF Connect sdsh-2g-zb | 2 | 64 | `TS110E-ZH-Z06` |
| `_TZ3210_wdexaypg` | "2CH Zigbee Dimmer Module" | 2 | 65 | `TS110E-ZH-Z06` |
| `_TZ3210_k1msuvg6` | OXT, GIRIER 1-gang | 1 | 64 | `TS110E-HK-1CH` |
| `_TZ3210_cyuyd5az` | EKF Connect sdsh-1g-zb | 1 | 64 | `TS110E-HK-1CH` |
| `_TZ3210_zxbtub8r` | Lonsonho, GIRIER 1-gang | 1 | 65 | `TS110E-HK-1CH` |
| `_TZ3210_pagajpog` | Lonsonho QS-Zigbee-D02-TRIAC-2C-LN, RTX ZDM2LN | 2 | 65..69 | `TS110E-KLT-2CH` |
| `_TZ3210_ngqk6jia` | Lonsonho QS-Zigbee-D02-TRIAC-LN_1, RTX ZDM1LN-MR, LEDRON QS-Zigbee-D06-TRIAC | 1 | 66..70 | `TS110E-KLT-1CH` |

- **The first three** look like the tested two-channel board and get its image, unchanged.
- **The one-channel three** get that firmware with one channel. The board, its dimming chip and
  its pins are inferred from a Wi-Fi sibling.
- **The last two ("klt")** are other boards. Their pins and frames were read from Tuya's public
  stock firmware; their dimming chip has not been seen. A remote control or a key on the power
  board, if the unit has one, stops working.
- With stock version 65 (`_TZ3210_wdexaypg`, `_TZ3210_zxbtub8r`) and on the klt names the network
  may not carry over: then pair the module again.

What is known and not known about each name, in full:
[other names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#other-names-experimental),
[one-channel names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#one-channel-names-experimental),
[klt names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#klt-names-experimental).

## Before you try

Read-only checks in Zigbee2MQTT. If one fails, stop.

1. Model `TS110E`, a name from the table, and an IEEE address that starts with `0xa4c138`.
2. `appVersion` as in the table.
3. The device's line in `database.db`, input clusters of endpoint 1:

   | Names | Expect | Another board: stop |
   |---|---|---|
   | the first three | endpoints 1, 2 and 242; clusters `[4, 5, 3, 6, 8, 61184, 0]` | a cluster 57345, 768 or 4096 |
   | the one-channel three | endpoints 1 and 242 only; the same clusters | a second light endpoint, or a cluster 57345, 768 or 4096 |
   | klt | the clusters include 57345; `_TZ3210_pagajpog` has a second light endpoint, `_TZ3210_ngqk6jia` has not | no cluster 57345 |

4. If you can open the unit (mains disconnected): photograph both sides of the boards **before**
   the conversion and post them. Photos of an opened unit are worth more than the conversion.

## Install

1. **OTA index.** Zigbee2MQTT → Settings → OTA updates → OTA index override file name:

   ```
   https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/home-dimmer_build/zigbee2mqtt/ota/index_router-EXPERIMENTAL.json
   ```

   It holds everything the default index has, plus these names. The default index never offers
   them anything.
2. **Converter, restart, update, wait, interview:** as for the tested board, steps 2 to 8 of
   [INSTALL-TS110E.md](INSTALL-TS110E.md#1-ota-index-and-converter), with three differences:
   - the model to wait for in step 6 is the one in the table above;
   - a one-channel name shows one light, not two;
   - on the klt names `switch_type` starts as `momentary` (choose `toggle` or `state` for a
     rocker switch).

   The power-cut caution there holds here too.
3. **Report** what you found, worked or not: the
   [board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml).

## If something is off

| What you see | What to do |
|---|---|
| A wall switch does nothing, or drives the other light | The switch pins differ on this board. Correct the pins of the `HK` token in `device_config`: [how](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#device_config) |
| The light stays dark although Zigbee2MQTT shows it on | The dimming chip is not the assumed one. No setting helps. The module stays on the network and can take a later build |
| klt names: fades flicker or jump | Set `fade_on_time` and `fade_off_time` to 0: changes then go with the dimming chip's own ramp |
| The module does not come back | Permit join: it joins as a new device |

## Report it

Worked or not: [open an issue](https://github.com/patapovich/open-dimmer/issues) with the
name, what Zigbee2MQTT showed before and after, and photos of the opened unit if you have them.
A report turns an experimental name into a tested one.
