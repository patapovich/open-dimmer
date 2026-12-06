# Open Dimmer

[![CI](https://github.com/patapovich/open-dimmer/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/patapovich/open-dimmer/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/patapovich/open-dimmer)](https://github.com/patapovich/open-dimmer/releases/latest)
[![License: MIT](https://img.shields.io/github/license/patapovich/open-dimmer)](LICENSE)

**Your Tuya Zigbee dimmer, the way it should have shipped.** Smooth fades. A wall switch that does
what you mean. Remotes that behave. Solid on the mesh. Open source, installed over Zigbee.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/img/zdms16-2-z2m.png" alt="AVATTO ZDMS16-2 two-channel Zigbee dimmer module" width="170"><br>
      <b>AVATTO ZDMS16-2</b><br>2 channels · two wires soldered once
    </td>
    <td align="center" width="50%">
      <img src="docs/img/ts110e-2gang-z2m.png" alt="Tuya TS110E two-gang Zigbee dimmer module" width="170"><br>
      <b>Tuya TS110E 2-gang</b><br>2 channels · <b>no soldering</b> · new
    </td>
  </tr>
</table>

**[Install](docs/INSTALL.md)** · [Features and settings](docs/FEATURES.md) ·
[Supported dimmers](#supported-dimmers) · [Project status](docs/STATUS.md)

## Why

- **Dimming that looks right.** Curves for LED and incandescent lamps, or one measured for your
  own lamp. Your fade times, per channel. Zigbee transitions followed.
- **A wall switch that feels right.** Tap: on / off. Hold: dim, the way you meant. Double tap:
  full. Double tap, triple tap and hold also reach Zigbee2MQTT as actions and can drive other
  lights, groups and scenes directly, also while Zigbee2MQTT is down.
- **Zigbee remotes that behave.** Bind a one-button remote, and its hold dims like the wall
  switch: the right way, stopping at the minimum instead of switching off. Two quick taps: full
  brightness. (Both are settings, off by default.)
- **A better neighbour on the mesh.** Battery remotes and sensors that talk through the dimmer
  keep working: no message is left waiting when one dozes off, and a dead route is reported so
  that a new one is found.
- **State you can trust.** Reports are acknowledged and sent again when lost, so Zigbee2MQTT
  shows what the light does. A Zigbee firmware update leaves the light as it is.
- **Solid.** Fixes from the newer Telink Zigbee SDK, and self-repair after a restart.
- **Easy in.** Over the air from the stock firmware, without pairing again. The TS110E needs no
  soldering at all.

Every setting: [docs/FEATURES.md](docs/FEATURES.md).

## Supported dimmers

| Dimmer | Manufacturer name in Zigbee2MQTT | Status | Install guide |
|---|---|---|---|
| **AVATTO ZDMS16-2** | `_TZE284_jtbgusdc`, `_TZE204_jtbgusdc`, `_TZE204_o9gyszw2` | **Tested** | [docs/INSTALL-ZDMS16-2.md](docs/INSTALL-ZDMS16-2.md): over the air, then two wires soldered once |
| **Tuya TS110E 2-gang** (ZH-Z06) | `_TZ3210_3mpwqzuu` | **Tested** on five modules, new in Zigbee firmware 1.2.0 | [docs/INSTALL-TS110E.md](docs/INSTALL-TS110E.md): one update over the air, **no soldering** |
| AVATTO ZDMS16-1 (1 channel) | `_TZE284_nqqylykc`, `_TZE204_nqqylykc`, `_TZE204_5cuocqty`, `_TZE204_huu3td85`, `_TZE284_huu3td85`, `_TZE204_2cyb66xl` | Untested, reports wanted | [docs/INSTALL-ZDMS16-UNTESTED.md](docs/INSTALL-ZDMS16-UNTESTED.md) |
| AVATTO ZDMS16-2 under another name | `_TZE204_fjms2pi9`, `_TZE284_fjms2pi9` | Untested, reports wanted | [docs/INSTALL-ZDMS16-UNTESTED.md](docs/INSTALL-ZDMS16-UNTESTED.md) |
| TS110E 2-gang look-alikes | `_TZ3210_tkkb1ym8` (QA QADZ2), `_TZ3210_jl1jvahv` (EKF Connect), `_TZ3210_wdexaypg` | Experimental | [docs/INSTALL-TS110E-EXPERIMENTAL.md](docs/INSTALL-TS110E-EXPERIMENTAL.md) |
| TS110E 1-gang | `_TZ3210_k1msuvg6` (OXT, GIRIER), `_TZ3210_cyuyd5az` (EKF Connect), `_TZ3210_zxbtub8r` (Lonsonho, GIRIER) | Experimental | [docs/INSTALL-TS110E-EXPERIMENTAL.md](docs/INSTALL-TS110E-EXPERIMENTAL.md) |
| TS110E "klt" line (Lonsonho, RTX, LEDRON) | `_TZ3210_pagajpog` (2-gang), `_TZ3210_ngqk6jia` (1-gang) | Experimental | [docs/INSTALL-TS110E-EXPERIMENTAL.md](docs/INSTALL-TS110E-EXPERIMENTAL.md) |

- **Tested:** at 230 V / 50 Hz with LED lamps and push buttons; 60 Hz is untested. What is
  inside both boards, with photos and pins: [docs/HARDWARE.md](docs/HARDWARE.md).
- **Untested, reports wanted:** most likely the same board. The Wi-Fi version of the 1-channel
  dimmer has the ZDMS16-2's board with one channel fitted, and its dimmer firmware uses the same
  pins. No module has been converted yet. With the OTA index and converter of the install guide
  set, Zigbee2MQTT offers them the update like a tested dimmer.
- **Experimental:** never converted, never opened. Only the separate experimental OTA index
  offers them the update.
- **Not supported:** modules that pair as `_TZE28C1000000_…` (a newer Tuya firmware: do not
  convert them) and modules with a Silicon Labs radio (for example the Tuya TS110F).

Have an untested or experimental one? Try it and fill in the
[board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml):
worked or not, both help, and photos of an opened module are worth a report on their own. One
report that it worked makes a name a tested one. A conversion cannot be undone over the air.

## Stock firmware vs Open Dimmer

Compared on the ZDMS16-2:

| | Stock firmware | Open Dimmer |
|---|---|---|
| Reading the switch | inconsistent | debounced; contact bounce and a switch held at power-up are ignored |
| Brightness changes | one fixed fade (2 s); Zigbee transitions ignored | adjustable fades; Zigbee transitions |
| Hold | slow fixed rate (~6 s over the range) | ~3 s over the full scale (adjustable); slow near the minimum; learns which way you want |
| Double tap, triple tap, hold | not reported | Zigbee2MQTT actions; can drive bound lights |

## Install

You need **Zigbee2MQTT** with the dimmer paired. The manufacturer name that Zigbee2MQTT shows
for the dimmer tells which guide is yours: [docs/INSTALL.md](docs/INSTALL.md).

- **Tuya TS110E:** one update over the air, no soldering:
  **[docs/INSTALL-TS110E.md](docs/INSTALL-TS110E.md)**
- **AVATTO ZDMS16-2:** over the air, then two wires soldered once:
  **[docs/INSTALL-ZDMS16-2.md](docs/INSTALL-ZDMS16-2.md)**. Later updates: [docs/UPDATING.md](docs/UPDATING.md)
- **AVATTO ZDMS16-1 and other untested AVATTO names:**
  [docs/INSTALL-ZDMS16-UNTESTED.md](docs/INSTALL-ZDMS16-UNTESTED.md)
- **Experimental TS110E names:**
  [docs/INSTALL-TS110E-EXPERIMENTAL.md](docs/INSTALL-TS110E-EXPERIMENTAL.md)

There is no way back to the stock firmware over the air.

**ZHA** (Home Assistant's own Zigbee integration) has a
[quirk file](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zha). One
user has run it on a ZDMS16-2: the Zigbee update over ZHA, the settings and the Open Dimmer
install worked ([issue #3](https://github.com/patapovich/open-dimmer/issues/3)); on a TS110E
it is still untried. With the quirk, ZHA shows each channel as a
light, the Open Dimmer settings as settings of the device, and the wall switch's single,
double and triple press, hold and release as events and device triggers. Open Dimmer installs
by itself there too (the Zigbee module does it at the first power-up with the two wires in
place) and updates with the Zigbee firmware. ZHA shows the dimmer chip's firmware, version and
health report, and has the `mcu_flasher` controls (hidden at first, as in Zigbee2MQTT); only
the custom curve's table is missing. All of it is checked in
software, with ZHA itself in front of the Zigbee firmware and a model of Open Dimmer behind it
([the list](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#dimmers-under-zha)).
If you try it on a dimmer, [tell how it went](https://github.com/patapovich/open-dimmer/issues).

## How it works

A dimmer module has two parts with firmware: the **Zigbee module**, which talks to Zigbee2MQTT,
and the **dimmer chip**, which drives the lamps.

- **ZDMS16-2:** Open Dimmer is the firmware of the dimmer chip (a PY32F002A). The Zigbee module
  runs this project's Zigbee firmware, a fork
  ([patapovich/tuya-zigbee-switch](https://github.com/patapovich/tuya-zigbee-switch)) of
  [romasku/tuya-zigbee-switch](https://github.com/romasku/tuya-zigbee-switch). The Zigbee
  firmware installs Open Dimmer through the two wires and keeps it up to date. Updates install
  while the light is off, and a failed one repairs itself.
- **TS110E:** the dimmer chip keeps its stock firmware. Open Dimmer's fades, curves and switch
  handling run inside the Zigbee module, so there is nothing to solder.

Both also get Zigbee Scenes and groups, bindings from the wall switch to other lights, and updates
over the air. What changed: the
[releases](https://github.com/patapovich/open-dimmer/releases) and the
[Zigbee firmware changelog](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/changelog_home_dimmer.md).
Project state: [docs/STATUS.md](docs/STATUS.md).

## Support

- **Bugs:** the [bug report form](https://github.com/patapovich/open-dimmer/issues/new?template=bug_report.yml) asks for what is needed (the dimmer,
  the Zigbee firmware build `1.2.0-…` and, on a ZDMS16, `mcu_version` and `mcu_build`).
- **An untested or experimental board:** the [board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml). Worked
  or not, both help. What is wanted most: [issue #2](https://github.com/patapovich/open-dimmer/issues/2).
- **Chat:** the [tuya-zigbee-switch Discord](https://discord.gg/4HAg2Fr565).

## Development

`make test` runs the host tests. `make SDK=<py32f0-template>/Libraries` builds the image with
`arm-none-eabi-gcc` and the PY32F0 SDK from
[IOsetting/py32f0-template](https://github.com/IOsetting/py32f0-template). A `vX.Y.Z` tag publishes
a release, and the Zigbee firmware's CI starts carrying it. Design notes:
[docs/BOOTLOADER.md](docs/BOOTLOADER.md).

## Credits and license

- [romasku/tuya-zigbee-switch](https://github.com/romasku/tuya-zigbee-switch): the Zigbee
  firmware this builds on.
- divadiow: the board picture (`docs/img/board-cn2-elektroda.png`,
  [elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html)). It is
  copied with credit and is not covered by this repository's license.
- [IOsetting/py32f0-template](https://github.com/IOsetting/py32f0-template): the PY32 SDK.
- The product pictures (`docs/img/*-z2m.png`) are from the Zigbee2MQTT device pages
  ([ZDMS16-2](https://www.zigbee2mqtt.io/devices/ZDMS16-2.html),
  [TS110E_2gang_2](https://www.zigbee2mqtt.io/devices/TS110E_2gang_2.html)) and are not covered by
  this repository's license.

MIT, see [LICENSE](LICENSE). No warranty: you work on a mains device at your own risk. Not
affiliated with AVATTO, Tuya or Puya.
