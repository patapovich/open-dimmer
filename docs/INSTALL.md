# Installing: which guide?

Every install starts in **Zigbee2MQTT** with the dimmer paired. The device's **About** tab shows
its manufacturer name (**Zigbee Manufacturer**), and that name picks the guide.

| Your dimmer | Manufacturer name | Guide |
|---|---|---|
| **AVATTO ZDMS16-2** | `_TZE284_jtbgusdc`, `_TZE204_jtbgusdc`, `_TZE204_o9gyszw2` | **[INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md)**: over the air, then two wires soldered once |
| **Tuya TS110E 2-gang** | `_TZ3210_3mpwqzuu` | **[INSTALL-TS110E.md](INSTALL-TS110E.md)**: one update over the air, no soldering |
| AVATTO ZDMS16-1 (1 channel) | `_TZE284_nqqylykc`, `_TZE204_nqqylykc`, `_TZE204_5cuocqty`, `_TZE204_huu3td85`, `_TZE284_huu3td85`, `_TZE204_2cyb66xl` | [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md): untested, most likely the same board; reports wanted |
| AVATTO ZDMS16-2 under another name | `_TZE204_fjms2pi9`, `_TZE284_fjms2pi9` | [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md): untested, most likely the same board; reports wanted |
| Another TS110E | one of the eight `_TZ3210_…` names listed in the guide | [INSTALL-TS110E-EXPERIMENTAL.md](INSTALL-TS110E-EXPERIMENTAL.md): experimental, checks to do first |

- **Any other name**, also `_TZE28C1000000_…`: not supported, do not convert
  ([supported dimmers](../README.md#supported-dimmers)).
- **ZDMS16-2 with an SWD programmer** instead of the two wires:
  [INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md).
- **Already installed:** [UPDATING.md](UPDATING.md) for the ZDMS16-2,
  [later updates](INSTALL-TS110E.md#later-updates) for the TS110E.
- **ZHA instead of Zigbee2MQTT:** the settings, the wall switch events and the dimmer chip's
  readings are there, and Open Dimmer installs by itself as with Zigbee2MQTT. One ZDMS16-2 has
  been converted under ZHA by a user; the TS110E is untried there
  ([what ZHA gets](../README.md#install)).
- There is no way back to the stock firmware over the air.

This page was the ZDMS16-2 guide until December 2026. What its links pointed to is now in
[INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md):
[the Zigbee firmware over the air](INSTALL-ZDMS16-2.md#1-zigbee-firmware-over-the-air),
[the two wires](INSTALL-ZDMS16-2.md#2-solder-two-wires),
[troubleshooting](INSTALL-ZDMS16-2.md#troubleshooting),
[the button rescue](INSTALL-ZDMS16-2.md#button-rescue) and
[other tuya-zigbee-switch devices](INSTALL-ZDMS16-2.md#other-tuya-zigbee-switch-devices).
