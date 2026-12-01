# Installing on a Tuya TS110E 2-gang dimmer

For the module that pairs as `_TZ3210_3mpwqzuu` (Zigbee model `TS110E`, board ZH-Z06).
**Nothing to open, nothing to solder:** one update over the air from Zigbee2MQTT, with the
module where it is.

1. [OTA index and converter](#1-ota-index-and-converter)
2. [Update](#2-update)
3. [Interview and settings](#3-interview-and-settings)

The dimmer chip keeps its stock firmware. Open Dimmer's fades, curves and switch handling run in
the Zigbee module, which is the only part that gets new firmware. The AVATTO ZDMS16-2 has a guide
of its own: [INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md).

## Before you start

- [ ] Zigbee2MQTT, with the dimmer paired: Zigbee model `TS110E`, manufacturer name
      `_TZ3210_3mpwqzuu` (Zigbee2MQTT lists it as `TS110E_2gang_2`)
- [ ] your settings noted (min / max level, switch type, power-on behaviour): they start from
      defaults
- [ ] your bindings, groups and scenes noted: you add them again afterwards

> [!IMPORTANT]
> **There is no way back over the air.** No stock firmware image of this model is public. Only a
> wired flash of a backup made before the conversion can take a module back.
>
> **This name only.** Other TS110E names look the same from the outside and can be other boards.
> Some are offered as experimental, with checks to do first:
> [INSTALL-TS110E-EXPERIMENTAL.md](INSTALL-TS110E-EXPERIMENTAL.md).

## 1. OTA index and converter

1. **OTA index.** Zigbee2MQTT → **Settings** → **OTA updates** → **OTA index override file
   name**:

   ```
   https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/home-dimmer_build/zigbee2mqtt/ota/index_router.json
   ```

   It lists this project's dimmers only. Other tuya-zigbee-switch devices in the same network:
   [merge the indexes](INSTALL-ZDMS16-2.md#other-tuya-zigbee-switch-devices).
2. **Converter.** Download `switch_custom.js` from
   [zigbee2mqtt/converters](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zigbee2mqtt/converters)
   into the `external_converters/` folder of the Zigbee2MQTT data directory (next to
   `configuration.yaml`; create the folder if needed).
3. **Restart** Zigbee2MQTT. Do this before the update: without the converter Zigbee2MQTT takes
   the converted module for an unknown device, and Home Assistant re-creates its entities.

With the index and the converter, Zigbee2MQTT and Home Assistant also show the conversion as an
ordinary update for an AVATTO ZDMS16 in the network
([INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md)). Start it only on the module you mean to convert.

## 2. Update

> [!CAUTION]
> **No power cut from the start of the update until the module is back.** When the download
> ends, the module restarts and Tuya's bootloader copies the new firmware into place. A power
> cut during that copy can make the bootloader write over the whole flash of the Zigbee module,
> including its calibration, MAC address and keys. The Zigbee module is then lost, and only a
> wired flash can bring it back (if at all). Do not switch the circuit off, and do not start
> the update during a thunderstorm or while electrical work is going on in the building.

1. **Update.** **OTA** page → check for updates on the dimmer → update. If the update stops on
   the way, start it again: it resumes.
2. **Wait.** About 15 s after the download the module is back on its own, in the same network
   (same device, no pairing). Only if its LED blinks instead: **Permit join**, and it joins as
   a new device.

## 3. Interview and settings

1. When Zigbee2MQTT shows the Zigbee model `TS110E-ZH-Z06` and the build `1.2.0-…`:
   **Interview**, then **Reconfigure** the device. If it still shows the stock device, restart
   Zigbee2MQTT first.
2. **Set your settings again**, in this order: `switch_type` (the default is `toggle`; choose
   `momentary` for push buttons), then `min_level` and `max_level`, `dimming_curve` and
   `power_on_behavior`. All defaults:
   [the TS110E page](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md#defaults).
3. **Bindings, groups and scenes** made under the stock firmware are gone, although
   Zigbee2MQTT may still list them: add them again. In Home Assistant, delete the stock
   device's entities that stay unavailable.

✅ The device shows two lights with the Open Dimmer settings. What each setting does:
[FEATURES.md](FEATURES.md).

## Later updates

New builds show up on the same OTA page. Download `switch_custom.js` again and restart
Zigbee2MQTT first, then update, then **Reconfigure**. One update is enough (the two updates of
[UPDATING.md](UPDATING.md) concern the ZDMS16-2 only), and the lights stay as they are while the
module restarts.

## Notes

- How the TS110E build works, where it differs from the ZDMS16-2 and what is still open:
  [the TS110E page](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md).
- What is inside the module, with photos and pins:
  [HARDWARE.md](HARDWARE.md#tuya-ts110e-zh-z06).
- Problems: the
  [bug report form](https://github.com/patapovich/open-dimmer/issues/new?template=bug_report.yml)
  asks for the build (`1.2.0-…`) and what Zigbee2MQTT shows for the device.
