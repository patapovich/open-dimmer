# Open Dimmer

<img src="docs/img/zdms16-2-z2m.png" alt="AVATTO ZDMS16-2 two-channel Zigbee dimmer module" width="200" align="right">

[![CI](https://github.com/patapovich/open-dimmer/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/patapovich/open-dimmer/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/patapovich/open-dimmer)](https://github.com/patapovich/open-dimmer/releases/latest)
[![License: MIT](https://img.shields.io/github/license/patapovich/open-dimmer)](LICENSE)

Open-source firmware for the **AVATTO ZDMS16-2** two-channel Zigbee dimmer. It gives smooth
dimming curves, wall switch gestures and settings per channel. You solder two wires once, and
after that every update comes over Zigbee.

The module has two chips: the **Zigbee module** (ZTU), which talks to Zigbee2MQTT, and the
**dimmer chip** (PY32), which drives the lamps and reads the wall switch. Open Dimmer is the
firmware of the dimmer chip. The Zigbee module runs the ZDMS16-2 build of
[patapovich/tuya-zigbee-switch](https://github.com/patapovich/tuya-zigbee-switch), a fork of
[romasku/tuya-zigbee-switch](https://github.com/romasku/tuya-zigbee-switch). That build installs
Open Dimmer and keeps it up to date.

## Contents

- [Features](#features) (every setting: [docs/FEATURES.md](docs/FEATURES.md))
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Zigbee firmware features](#zigbee-firmware-features)
- [Support](#support)
- [Development](#development)
- [Credits and license](#credits-and-license)

## Features

The stock firmware dims linearly at one fixed rate, shares one power-on setting between the two
channels and reports only on, off and level. Open Dimmer adds, per channel:

- dimming curves for LED and incandescent lamps, and a custom curve measured for your lamp
  ([docs/CUSTOM-CURVE.md](docs/CUSTOM-CURVE.md));
- lamp compensation, for LED lamps that stay brighter at the bottom of a dim-down than when
  switched on there;
- adjustable fade and hold times, and it follows Zigbee transitions;
- wall switch gestures (single, double, triple press and hold) as Zigbee2MQTT actions, and
  three wall switch modes: normal, detached and off; a double tap to full brightness;
- network reset by quick presses of the wall switch, as with the stock firmware (the count is a
  setting, at least 8);
- power-on behaviour and level, start boost for LED drivers, auto-off timer, identify;
- health reports;
- safe updates over Zigbee: they install while the light is off (a day later at the latest), and
  a failed update reinstalls itself.

Every feature and setting, with its values and default: [docs/FEATURES.md](docs/FEATURES.md).

### The wall switch: stock vs Open Dimmer

The stock firmware is quirky in use: it reads the wall switch inconsistently and reacts slowly.

| | Stock firmware | Open Dimmer |
|---|---|---|
| Reading the switch | inconsistent | debounced; contact bounce and a switch held at power-up are ignored |
| Brightness changes | one fixed fade (2 s); Zigbee transitions ignored | adjustable fades; Zigbee transitions |
| Tap | on / off | on / off; from dark quickly to the stored level |
| Hold | slow fixed rate (~6 s over the range) | ~3 s over the range (adjustable); from dark it starts at the minimum; slow near the minimum; learns which way you want at each brightness |
| Double, triple press, hold | not reported | Zigbee2MQTT actions; can drive bound lights |
| Double tap | – | full brightness (can be turned off) |
| Modes | the switch always drives the light | normal, detached (only reports), off |
| Stuck input | – | a hold ends by itself |

## Requirements

- **AVATTO ZDMS16-2**, Tuya models `_TZE284_jtbgusdc` and `_TZE204_jtbgusdc`. Tested at
  230 V / 50 Hz with LED lamps and push buttons; 60 Hz is untested:
  [reports welcome](#support). A third variant, `_TZE204_o9gyszw2`, has the same board and was
  converted and installed on one unit; photos, pinout and its factory firmware versions:
  [docs/variant-tze204-o9gyszw2.md](docs/variant-tze204-o9gyszw2.md).
- **Other modules (not tested):** what is known and what to check first:
  [docs/other-boards.md](docs/other-boards.md).
  - The 1-channel **AVATTO ZDMS16-1** (`_TZE204_nqqylykc`, `_TZE284_nqqylykc`, `_TZE204_5cuocqty`
    and three more names) looks like the same board with one channel. It has an image of its own,
    and the OTA index offers it the conversion, as it does to the ZDMS16-2 names
    `_TZE204_fjms2pi9` / `_TZE284_fjms2pi9`. No unit of these names has been converted yet: at
    your own risk, and a conversion cannot be undone. **Testers wanted:**
    [open an issue](https://github.com/patapovich/open-dimmer/issues) with what Zigbee2MQTT shows
    for the device (manufacturer name, app version, firmware build) and photos of both sides of
    the board.
  - A module that pairs as **`_TZE28C1000000_…`** runs a newer Tuya firmware. **Do not convert it
    yet:** nobody knows whether that conversion works or whether it can leave the module dead.
    The same details in an issue help to find out.
  - Modules with a Silicon Labs radio (for example the Tuya **TS110F**, manufacturer code 4098)
    cannot run this firmware.
- **Zigbee2MQTT**, with the dimmer paired.
- A **soldering iron** and two thin wires, or an [SWD programmer](docs/INSTALL-PROGRAMMER.md) (e.g. ST-Link
  or a Raspberry Pi Pico) instead.

## Quick start

1. **Zigbee firmware over the air** from Zigbee2MQTT. The module stays closed.
2. **Solder two wires** inside the module, with the mains disconnected. The Zigbee module stays
   in place.
3. **Close the module and switch it on.** Open Dimmer installs itself in a few seconds.

![The dimmer with the two wires from the Zigbee module down to the dimmer chip](docs/img/two-wires-side.jpg)

Full guide with pictures: **[docs/INSTALL.md](docs/INSTALL.md)**.

> [!WARNING]
> **Mains voltage.** The low-voltage side is not isolated from the mains. Open the module only
> with all mains wires disconnected, and close it before you reconnect them.

> [!NOTE]
> Open Dimmer replaces the stock dimmer firmware for good, and the dimmer's settings go back to
> defaults.

## Zigbee firmware features

These work with the stock dimmer chip and with Open Dimmer:

- two dimmable lights with min / max, switch type, power-on behaviour and on level;
- Zigbee Scenes and groups;
- direct control: lights and groups bound to the wall switch follow its on, off and hold, also
  without the coordinator;
- updates over the air, and conversion from the stock Zigbee firmware: the module keeps its
  network (no re-pairing) and shows its factory model as `factory_identity`.

With Open Dimmer, the Zigbee firmware also:

- installs and updates Open Dimmer by itself;
- shows every Open Dimmer setting in Zigbee2MQTT;
- lets wall switch gestures drive bound lights, including double and triple press actions and
  scene recall.

Scenes, bindings and every other setting: [docs/FEATURES.md](docs/FEATURES.md).

What changed: the [releases](https://github.com/patapovich/open-dimmer/releases) and the
[Zigbee firmware changelog](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/changelog_home_dimmer.md).
Project state and datapoints: [docs/STATUS.md](docs/STATUS.md).

**Coming next:** fixes from field reports, acknowledged reports, and a build for the Tuya TS110E
2-gang dimmer (`_TZ3210_3mpwqzuu`) with the same settings as Open Dimmer. Details and what is
planned later: [docs/STATUS.md#coming-next](docs/STATUS.md#coming-next).

## Support

- **Bugs and test reports:** [open an issue](https://github.com/patapovich/open-dimmer/issues).
  Add the dimmer's model, `mcu_version` and the Zigbee firmware build (`1.1.3-…`).
- **Chat:** the [tuya-zigbee-switch Discord](https://discord.gg/4HAg2Fr565).

## Development

You need `arm-none-eabi-gcc` and the PY32F0 SDK from
[IOsetting/py32f0-template](https://github.com/IOsetting/py32f0-template). CI pins the commit.

```
make test                                  # host tests
make SDK=<py32f0-template>/Libraries       # build/zdms16_py32.img
```

A `vX.Y.Z` tag publishes a release (`tools/release/release.sh`), and the Zigbee firmware's CI
starts carrying it. Design notes: [docs/BOOTLOADER.md](docs/BOOTLOADER.md).

## Credits and license

- [romasku/tuya-zigbee-switch](https://github.com/romasku/tuya-zigbee-switch): the Zigbee
  firmware this builds on.
- divadiow: the board and pinout pictures (`docs/img/*-elektroda.png`,
  [elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html)). They are
  copied with credit and are not covered by this repository's license.
- [IOsetting/py32f0-template](https://github.com/IOsetting/py32f0-template): the PY32 SDK.
- The product picture (`docs/img/zdms16-2-z2m.png`) is from the
  [Zigbee2MQTT device page](https://www.zigbee2mqtt.io/devices/ZDMS16-2.html) and is not
  covered by this repository's license.

MIT, see [LICENSE](LICENSE). No warranty: you work on a mains device at your own risk. Not
affiliated with AVATTO, Tuya or Puya.
