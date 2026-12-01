# Installing: which guide?

Every install starts in **Zigbee2MQTT** with the dimmer paired. The device page shows the
manufacturer name that picks the guide.

| Your dimmer | Manufacturer name | Guide |
|---|---|---|
| **AVATTO ZDMS16-2** | `_TZE284_jtbgusdc`, `_TZE204_jtbgusdc`, `_TZE204_o9gyszw2` | **[INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md)**: over the air, then two wires soldered once |
| **Tuya TS110E 2-gang** | `_TZ3210_3mpwqzuu` | **[INSTALL-TS110E.md](INSTALL-TS110E.md)**: over the air, nothing to open |
| AVATTO ZDMS16-1, or a ZDMS16-2 under another name | `_TZE204_nqqylykc`, `_TZE204_fjms2pi9` and others | [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md): untested, most likely the same board; reports wanted |
| Another TS110E | another `_TZ3210_…` name | [INSTALL-TS110E-EXPERIMENTAL.md](INSTALL-TS110E-EXPERIMENTAL.md): experimental, checks to do first |

- **ZDMS16-2 with an SWD programmer** instead of the two wires:
  [INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md).
- **Already installed:** [UPDATING.md](UPDATING.md) for the ZDMS16-2,
  [later updates](INSTALL-TS110E.md#later-updates) for the TS110E.
- There is no way back to the stock firmware over the air.

This page was the ZDMS16-2 guide until December 2026. What its links pointed to is now in
[INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md):
[the Zigbee firmware over the air](INSTALL-ZDMS16-2.md#1-zigbee-firmware-over-the-air),
[the two wires](INSTALL-ZDMS16-2.md#2-solder-two-wires),
[troubleshooting](INSTALL-ZDMS16-2.md#troubleshooting),
[the button rescue](INSTALL-ZDMS16-2.md#button-rescue) and
[other tuya-zigbee-switch devices](INSTALL-ZDMS16-2.md#other-tuya-zigbee-switch-devices).
