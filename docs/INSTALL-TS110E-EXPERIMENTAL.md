# Installing on an experimental TS110E name

For Tuya TS110E dimmer modules whose manufacturer name is **not** `_TZ3210_3mpwqzuu` (that one
is tested: [INSTALL-TS110E.md](INSTALL-TS110E.md)). The Zigbee firmware has images for eight
more names, in three groups. **No module of any of them has been converted or opened**, and
they get the update only from a separate OTA index that you set yourself. Every report helps,
worked or not; one report that it worked makes a name a tested one.

> [!WARNING]
> **Experimental: at your own risk.** The conversion is one-way over the air. If the board is not
> what the image assumes, the light can stay dark and the wall switches can be dead or swapped,
> and nothing reports an error. Only a wired flash could take a module back: of a backup made
> before the conversion or, for the two "klt" names, of Tuya's public stock image (nobody has
> tried that).

Untested AVATTO names (ZDMS16-1 and others) have a page of their own:
[INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md).

## The names

The manufacturer name is on the device's **About** tab in Zigbee2MQTT (**Zigbee
Manufacturer**). "Gang" is the sellers' word for a channel. The "klt" group is named after its
stock firmware, Tuya's `klt` build.

| Group | Manufacturer name | Sold as | Channels | Stock `appVersion` | Zigbee model after the conversion |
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
| **2-gang look-alike** | The tested TS110E's image, unchanged. | What the stock firmware reports matches the tested board: version, clusters and defaults. `_TZ3210_wdexaypg` was sold from the tested name's listings, but runs another stock build. | The board, the dimmer chip and the wall switch pins. | [other names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#other-names-experimental) |
| **1-gang** | The tested firmware with one channel. It has never run on a module. | The stock firmware is the tested board's generation. The dimmer chip, its level frame and the pins come from the published description of a 1-gang dimmer's Wi-Fi version. | The board, the dimmer chip and every pin. | [one-channel names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#one-channel-names-experimental) |
| **klt** | An image of its own per name: other pins, another level frame. Neither has run on a module. | Tuya's stock firmware of both names is public: the pins and the frames were read from it. | The dimmer chip: nobody has seen it. | [klt names](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#klt-names-experimental) |

On the klt names a remote control or a key on the power board, if the module has one, stops
working.

## Before you start

Note your settings (min / max level, switch type, power-on behaviour) and your bindings, groups
and scenes: the conversion resets them, as on the tested board
([its checklist](INSTALL-TS110E.md#before-you-start)).

Then check, read-only, in Zigbee2MQTT. If a check fails: stop.

1. The **About** tab shows the Zigbee model `TS110E`, a manufacturer name from
   [the table](#the-names), and an IEEE address that starts with `0xa4c138`.
2. The device's line in `database.db` (Zigbee2MQTT data directory) shows the `appVersion` of
   the table and:

   | Group | Endpoints | Input clusters of endpoint 1 | Another board: stop |
   |---|---|---|---|
   | **2-gang look-alike** | 1, 2 and 242 | `[4, 5, 3, 6, 8, 61184, 0]` | a cluster 57345, 768 or 4096 |
   | **1-gang** | 1 and 242 only | `[4, 5, 3, 6, 8, 61184, 0]` | a second light endpoint, or a cluster 57345, 768 or 4096 |
   | **klt** | `_TZ3210_pagajpog`: a second light endpoint. `_TZ3210_ngqk6jia`: no second light endpoint | include 57345 | no cluster 57345 |

If you can open the module (**all mains wires disconnected: the board is not isolated from the
mains**), photograph both sides of the boards before the conversion and add the photos to the
board report. Photos of an opened module are worth more than a conversion report. What the
assumed board has inside:

| Group | Inside |
|---|---|
| **2-gang look-alike** | a power board marked "ZH-Z06", a Zigbee module marked "ZT3L" and one 20-pin chip on the controller board |
| **1-gang** | a Zigbee module marked "ZT3L" and one small chip on the controller board |
| **klt** | a Zigbee module marked "ZTU"; the chip next to it is what nobody has seen yet |

Photos of the tested board, to compare with: [HARDWARE.md](HARDWARE.md#tuya-ts110e-zh-z06).

## Install

1. **OTA index.** Zigbee2MQTT → **Settings** → **OTA updates** → **OTA index override file
   name**:

   ```
   https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/home-dimmer_build/zigbee2mqtt/ota/index_router-EXPERIMENTAL.json
   ```

   This experimental OTA index holds everything the default OTA index has, plus these names.
   The default one never offers them anything.
2. **Follow the tested board's guide from its converter to its end** (converter, restart,
   update, wait, interview, settings, bindings): [INSTALL-TS110E.md](INSTALL-TS110E.md#1-ota-index-and-converter),
   from item 2 of its step 1. Its power-cut caution holds here too. What differs:

   | Group | Zigbee model to wait for (its step 3) | Zigbee2MQTT shows | `switch_type` at first |
   |---|---|---|---|
   | **2-gang look-alike** | `TS110E-ZH-Z06` | two lights | `toggle` |
   | **1-gang** | `TS110E-HK-1CH` | one light | `toggle` |
   | **klt** | `TS110E-KLT-2CH` or `TS110E-KLT-1CH` | two lights or one | `momentary` (choose `toggle` or `state` for a rocker switch) |

   With stock `appVersion` 65 (`_TZ3210_wdexaypg`, `_TZ3210_zxbtub8r`) and on the klt names the
   network may not carry over: then **Permit join**, and the module joins as a new device.
3. **Set the OTA index back** to the default one
   ([INSTALL-TS110E.md, step 1](INSTALL-TS110E.md#1-ota-index-and-converter)). The converted
   module takes its later updates from it, and the experimental index is not meant to stay
   set.
4. **Report** what you found, worked or not: the
   [board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml)
   asks for the name, what Zigbee2MQTT showed before and after, and photos of the opened module
   if you have them.

## Troubleshooting

| What you see | Group | What to do |
|---|---|---|
| A wall switch does nothing, or drives the other light | any | The switch pins differ on this board. Correct the pins of the `HK` token in `device_config`: [how](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#device_config) |
| The light stays dark although Zigbee2MQTT shows it on | any | The dimmer chip is not the assumed one. No setting helps. The module stays on the network and can take a later build |
| Fades flicker or jump | klt | Set `fade_on_time` and `fade_off_time` to 0: changes then go with the dimmer chip's own ramp |
| The module is not back a minute after the download | any | **Permit join**: it joins as a new device |
