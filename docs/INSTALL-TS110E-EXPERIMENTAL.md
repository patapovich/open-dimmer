# Installing on an experimental TS110E name

For Tuya TS110E dimmer modules whose name is **not** `_TZ3210_3mpwqzuu` (that one is tested:
[INSTALL-TS110E.md](INSTALL-TS110E.md)). The fork builds images for eight more names, in three
groups. **No unit of any of them has been converted or opened**, and they get the update only
from an index you choose yourself. A report, worked or not, turns a name into a tested one.

> [!WARNING]
> **Experimental: at your own risk.** The conversion is one-way over the air. If the board is not
> what the image assumes, the light can stay dark and the wall switches can be dead or swapped,
> and nothing reports an error. Only a wired flash could take a unit back: of a dump made before
> the conversion or, for the klt names, of Tuya's public stock image (nobody has tried that).

Untested AVATTO names (ZDMS16-1 and others) have a page of their own:
[INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md).

## The names

The name shows on the device page in Zigbee2MQTT.

| Group | Tuya name | Sold as | Channels | Stock `appVersion` | Model after the conversion |
|---|---|---|---|---|---|
| **2-gang look-alike** | `_TZ3210_tkkb1ym8` | QA QADZ2 | 2 | 64 | `TS110E-ZH-Z06` |
| **2-gang look-alike** | `_TZ3210_jl1jvahv` | EKF Connect sdsh-2g-zb | 2 | 64 | `TS110E-ZH-Z06` |
| **2-gang look-alike** | `_TZ3210_wdexaypg` | "2CH Zigbee Dimmer Module" | 2 | 65 | `TS110E-ZH-Z06` |
| **1-gang** | `_TZ3210_k1msuvg6` | OXT, GIRIER 1-gang | 1 | 64 | `TS110E-HK-1CH` |
| **1-gang** | `_TZ3210_cyuyd5az` | EKF Connect sdsh-1g-zb | 1 | 64 | `TS110E-HK-1CH` |
| **1-gang** | `_TZ3210_zxbtub8r` | Lonsonho, GIRIER 1-gang | 1 | 65 | `TS110E-HK-1CH` |
| **klt** | `_TZ3210_pagajpog` | Lonsonho QS-Zigbee-D02-TRIAC-2C-LN, RTX ZDM2LN | 2 | 65..69 | `TS110E-KLT-2CH` |
| **klt** | `_TZ3210_ngqk6jia` | Lonsonho QS-Zigbee-D02-TRIAC-LN_1, RTX ZDM1LN-MR, LEDRON QS-Zigbee-D06-TRIAC | 1 | 66..70 | `TS110E-KLT-1CH` |

A TS110E under any other name is offered nothing.

## What each group gets

| Group | The image | What it rests on | Not known | In full |
|---|---|---|---|---|
| **2-gang look-alike** | The tested TS110E's image, unchanged. | What the stock firmware reports matches the tested board: version, clusters and defaults. `_TZ3210_wdexaypg` was sold from the tested name's listings, but runs another stock build. | The board, the dimming chip and the wall switch pins. | [other names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#other-names-experimental) |
| **1-gang** | The tested firmware with one channel. It has never run on a unit. | The stock firmware is the tested board's generation. The dimming chip, its level frame and the pins come from the published description of a Wi-Fi 1-gang sibling. | The board, the dimming chip and every pin. | [one-channel names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#one-channel-names-experimental) |
| **klt** | An image of its own per name: other pins, another level frame. Neither has run on a unit. | Tuya's stock firmware of both names is public: the pins and the frames were read from it. | The dimming chip: nobody has seen it. A remote control or a key on the power board, if the unit has one, stops working. | [klt names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#klt-names-experimental) |

The network may not carry over from stock version 65 (`_TZ3210_wdexaypg`, `_TZ3210_zxbtub8r`) and
on the klt names: then pair the module again.

## Before you try

Read-only checks in Zigbee2MQTT. If one fails, stop.

1. Model `TS110E`, a name from [the table](#the-names), and an IEEE address that starts with
   `0xa4c138`.
2. `appVersion` as in the table.
3. The device's line in `database.db` (Zigbee2MQTT data directory):

   | Group | Endpoints | Input clusters of endpoint 1 | Another board: stop |
   |---|---|---|---|
   | **2-gang look-alike** | 1, 2 and 242 | `[4, 5, 3, 6, 8, 61184, 0]` | a cluster 57345, 768 or 4096 |
   | **1-gang** | 1 and 242 only | `[4, 5, 3, 6, 8, 61184, 0]` | a second light endpoint, or a cluster 57345, 768 or 4096 |
   | **klt** | `_TZ3210_pagajpog`: a second light endpoint. `_TZ3210_ngqk6jia`: none | include 57345 | no cluster 57345 |

4. If you can open the unit (mains disconnected): photograph both sides of the boards **before**
   the conversion and post them. Photos of an opened unit are worth more than the conversion.

## Install

1. **OTA index.** Zigbee2MQTT → Settings → OTA updates → OTA index override file name:

   ```
   https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/home-dimmer_build/zigbee2mqtt/ota/index_router-EXPERIMENTAL.json
   ```

   It holds everything the default index has, plus these names. The default index never offers
   them anything.
2. **Converter, restart, update, wait, interview:** steps 2 to 8 of the tested board's guide,
   [INSTALL-TS110E.md](INSTALL-TS110E.md#1-ota-index-and-converter). Its power-cut caution holds
   here too. What differs:

   | Group | Model to wait for (step 6) | Zigbee2MQTT shows | `switch_type` at first |
   |---|---|---|---|
   | **2-gang look-alike** | `TS110E-ZH-Z06` | two lights | `toggle` |
   | **1-gang** | `TS110E-HK-1CH` | one light | `toggle` |
   | **klt** | `TS110E-KLT-2CH` or `TS110E-KLT-1CH` | two lights or one | `momentary` (choose `toggle` or `state` for a rocker switch) |

3. **Report** what you found, worked or not: the
   [board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml)
   asks for the name, what Zigbee2MQTT showed before and after, and photos of the opened unit
   if you have them.

## If something is off

| What you see | Group | What to do |
|---|---|---|
| A wall switch does nothing, or drives the other light | any | The switch pins differ on this board. Correct the pins of the `HK` token in `device_config`: [how](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#device_config) |
| The light stays dark although Zigbee2MQTT shows it on | any | The dimming chip is not the assumed one. No setting helps. The module stays on the network and can take a later build |
| Fades flicker or jump | klt | Set `fade_on_time` and `fade_off_time` to 0: changes then go with the dimming chip's own ramp |
| The module does not come back | any | Permit join: it joins as a new device |
