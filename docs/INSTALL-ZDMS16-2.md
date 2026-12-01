# Installing Open Dimmer on an AVATTO ZDMS16-2

For the module that pairs as `_TZE284_jtbgusdc`, `_TZE204_jtbgusdc` or `_TZE204_o9gyszw2`
(Zigbee model `TS0601`).

> [!NOTE]
> A **ZDMS16-1** (1 channel) or a ZDMS16-2 that pairs as `_TZE204_fjms2pi9` / `_TZE284_fjms2pi9`
> is untested: read [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md) before step 1.

1. [Zigbee firmware over the air](#1-zigbee-firmware-over-the-air), from Zigbee2MQTT.
2. [Two wires](#2-solder-two-wires) soldered inside the module.
3. [Close and power on](#3-close-and-power-on): Open Dimmer installs itself.

The module has two parts with firmware: the **Zigbee module** (a Tuya ZTU), the small board with
the antenna, and the **dimmer chip** (a PY32F002A) on the main board. The two wires let the
Zigbee module install Open Dimmer on the dimmer chip. In Zigbee2MQTT the names that start with
`mcu_` are about the dimmer chip.

With an SWD programmer (tested: a Raspberry Pi Pico) instead of the wires:
[INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md).

Already installed? [UPDATING.md](UPDATING.md).

## Before you start

- [ ] Zigbee2MQTT, with the dimmer paired under one of the three names
- [ ] a fine-tipped soldering iron
- [ ] two thin insulated wires, a few cm long (e.g. 30 AWG wire-wrap)

> [!CAUTION]
> **Mains voltage.** The board is not isolated from the mains. Disconnect all mains wires
> before you open the module, and close it before you reconnect them.

> [!IMPORTANT]
> **One-way.** There is no way back to the stock Zigbee firmware over the air (step 1), and
> Open Dimmer replaces the stock dimmer firmware for good (step 3). **The settings then go back
> to defaults:** `min_level` 51 (20 %), `max_level` 254 (100 %), `switch_type` `toggle`,
> `power_on_behavior` `off`. Note yours before you start.

## 1. Zigbee firmware over the air

The module stays closed and keeps working with its stock dimmer firmware.

> [!IMPORTANT]
> **1 MB Zigbee modules only.** The Zigbee firmware needs a Zigbee module with 1 MB of flash.
> Every ZDMS16-2 seen so far has one, but nothing in Zigbee2MQTT shows a stock module's flash
> size: it cannot be checked beforehand. On a 512 KB module the firmware would hang at its
> first start-up, and only a wired flash (over the SWS pad) could bring the module back.

1. **OTA index.** Zigbee2MQTT → **Settings** → **OTA updates** → **OTA index override file
   name**:

   ```
   https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/home-dimmer_build/zigbee2mqtt/ota/index_router.json
   ```

   It lists this project's dimmers only. Other tuya-zigbee-switch devices in the same network:
   [merge the indexes](#other-tuya-zigbee-switch-devices).
2. **Converter.** Download `switch_custom.js` from
   [zigbee2mqtt/converters](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zigbee2mqtt/converters)
   into the `external_converters/` folder of the Zigbee2MQTT data directory (next to
   `configuration.yaml`; create the folder if needed).
3. **Restart** Zigbee2MQTT.

   > [!IMPORTANT]
   > **Offered to every dimmer this firmware supports.** With the index and the converter,
   > Zigbee2MQTT and Home Assistant show the conversion as an ordinary update for each of them
   > in the network: also a ZDMS16-1 or a `fjms2pi9` module (untested:
   > [INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md) first) and a Tuya TS110E
   > `_TZ3210_3mpwqzuu` ([INSTALL-TS110E.md](INSTALL-TS110E.md)). Start it only on the module
   > you mean to convert.
4. **Make sure the power stays on** from the start of the update until the module is back.

   > [!CAUTION]
   > **No power cut while the module is away.** When the download ends, the module restarts
   > and Tuya's bootloader copies the new firmware into place. A power cut during that copy can
   > make the bootloader write over the whole flash of the Zigbee module, including its
   > calibration, MAC address and keys. The Zigbee module is then lost, and only a wired flash
   > can bring it back (if at all). Do not switch the circuit off, and do not start the update
   > during a thunderstorm or while electrical work is going on in the building.
5. **Update.** **OTA** page → check for updates on the dimmer → update.
6. **Wait.** After the download the module can be away up to ~6 minutes with its LED dark. It
   comes back on its own: the new firmware takes over the network of the stock firmware (same
   device, same IEEE address, no pairing). Do not remove the device from Zigbee2MQTT. Only if
   it is still missing ~10 minutes after the download ended: **Permit join** (it then joins as
   a new device).
7. When Zigbee2MQTT shows the Zigbee model `TS0601-ZDMS16-2` and the build `1.2.0-…`:
   **Interview**, then **Reconfigure** the device.

✅ `mcu_firmware` shows "Tuya (stock)".

A conversion from the stock firmware goes straight to the normal build. Only a module that ran
this Zigbee firmware before 1.2.0 (a build `1.1.3-…`) gets there with two updates
([UPDATING.md](UPDATING.md#two-updates-to-120)): if the build shown is `1.2.0-ebfc1d3d`, it is
on the transition build between them, which cannot install Open Dimmer. Check for updates and
update once more before you go on to step 2.

More detail: the Zigbee firmware's own
[conversion guide](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#conversion)
(its Permit join step is only the fallback of item 6 here).

## 2. Solder two wires

1. **Mains off:** disconnect all mains wires, then open the module.
2. **Make room:** bend the Zigbee module carefully aside to reach CN2, the row of four pads
   next to the dimmer chip on the main board. The Zigbee module does not need to be desoldered.
3. **Find D3 and D7 on the Zigbee module.** They are on the edge that also has C0, SWS, B6, A0
   and A1, and are its first two pads counted from the antenna end. Nothing else is connected
   to D3 and D7.

   | Zigbee module: D3 and D7 | Main board: CN2 |
   |---|---|
   | ![Zigbee module front view with D3 and D7 marked](img/ztu-d3-d7-swc-swd.png) | ![The main board: CN2 next to the dimmer chip](img/board-cn2-elektroda.png) |

   *The right-hand picture shows the 1-channel Wi-Fi version of this board: on a ZDMS16-2 the
   empty position Q2 holds the second channel's MOSFET. CN2 and the dimmer chip are the same.*

4. **Solder:**

   | Zigbee module pad | → | CN2 pad |
   |---|---|---|
   | **D3** | → | **SWC** (pad 2) |
   | **D7** | → | **SWD** (pad 1) |

   ![The two wires from the Zigbee module down to CN2](img/two-wires-side.jpg)

5. **Check:** no solder bridges, and the wires touch nothing else. Bend the Zigbee module back.

## 3. Close and power on

1. Close the module, reconnect it and switch the mains on.
2. Wait about 10 s. The lamps stay dark while Open Dimmer installs.
3. **Reconfigure** the device in Zigbee2MQTT.
4. Set your settings again. A push button needs `switch_type` `momentary`.

✅ `mcu_firmware` shows "Open Dimmer", `mcu_version` 2.x.y, and the Open Dimmer settings appear
per channel: dimming curve, power-on behaviour, fade and hold times, wall switch gestures as
`action`.

`power_on_behavior` is now one per channel: update automations that use the shared one.

## Troubleshooting

The controls of the two-wire link are hidden by default. To see them, set the device option
`mcu_flasher` to `show` (the device's **Settings (specific)** tab): the settings `mcu_flasher`,
`mcu_flasher_confirm` and `mcu_flasher_status` then appear on the **Exposes** tab. The option
and the first setting share a name: the option takes `hide` or `show`, the setting takes the
name of a job.

To power-cycle the module, switch its power off for a few seconds and on again.

| Problem | Do |
|---|---|
| `mcu_firmware` "power-cycle the module to install Open Dimmer" | The wires were there before step 1. Power-cycle the module. |
| `mcu_firmware` still "Tuya (stock)" | Read `mcu_flasher_status`. |
| `mcu_flasher_status` "no answer (wires? power?)" | Disconnect all mains wires, open the module and check the two joints. |
| Light and wall switch dead after a failed install | The failed attempt leaves the dimmer chip stopped. Power-cycle the module. |
| Start the install again | Write `install` to `mcu_flasher_confirm`, then within 60 s choose `install` in the setting `mcu_flasher`. Power-cycle the module when the status asks for it. |
| Power cut during the install | Switch on again: the install continues or starts over by itself. |
| No `mcu_flasher` settings after the transition build | They come back with the second update (the normal build): [UPDATING.md](UPDATING.md#two-updates-to-120). |
| `mcu_flasher_status` "kept" (error 16) after `abort` or a second `install` | The install had already removed the dimmer chip's read protection, so the chip may be without firmware and the install stays armed. Power-cycle the module: the install continues. |
| Open Dimmer does not work after an update and does not repair itself | The [button rescue](#button-rescue). |

The automatic install runs once per module, at the first power-up that sees the wires; a
module that already runs Open Dimmer is left alone.

## Button rescue

For a module whose Open Dimmer does not work after an update and did not repair itself. The
button rescue makes the dimmer chip's bootloader install the version the Zigbee firmware
carries, if it differs from the one on the chip. The module stays closed.

1. Power off.
2. Hold the module button (through the case) and power on.
3. Let go within 5 s after the LED lights up.

The LED blinks slowly while the module waits and fast while it writes. With nothing to install
the light starts after ~30 s.

## Later updates

Later updates come over the air and the module stays closed: the Zigbee firmware carries Open
Dimmer and updates the dimmer chip by itself while the light is off. The steps are in
[UPDATING.md](UPDATING.md), with the two special cases: the two updates from a Zigbee firmware
build before 1.2.0, and the bootloader v3 that Open Dimmer 2.2.8 needs.

## Other tuya-zigbee-switch devices

Only needed if other devices in the network run upstream tuya-zigbee-switch firmware. This
project's Zigbee firmware is a fork of it
([patapovich/tuya-zigbee-switch](https://github.com/patapovich/tuya-zigbee-switch), "the fork"
below).

- **Converter:** the fork's `switch_custom.js` takes the place of upstream's file of the same
  name. It also covers upstream's devices as of the fork's last merge from upstream; a device
  added upstream after that is missing.
- **OTA index:** Zigbee2MQTT takes one OTA index override, and the fork's lists only its own
  dimmers (the AVATTO ZDMS16 family and the TS110E `_TZ3210_3mpwqzuu`). Merge the two into a
  local file: run the script below in the Zigbee2MQTT data directory (needs `curl` and `jq`
  1.6+), set the OTA index override to `ota_index.json`, and run it again for new releases. The
  file is replaced only when both downloads succeed.

```
curl -fsSL -o ota_upstream.json https://raw.githubusercontent.com/romasku/tuya-zigbee-switch/refs/heads/main/zigbee2mqtt/ota/index_router.json &&
curl -fsSL -o ota_fork.json https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/refs/heads/home-dimmer_build/zigbee2mqtt/ota/index_router.json &&
jq -s '(.[1] | map(.manufacturerName[]?)) as $m
       | [.[0][] | select(any(.manufacturerName[]?; IN($m[])) | not)] + .[1]' \
  ota_upstream.json ota_fork.json > ota_index.json.new &&
mv ota_index.json.new ota_index.json
```

## Notes

- `device_config` (the Zigbee firmware's configuration string) contains the token `SWD3D7;`:
  the two-wire link on D3 and D7. Leave it there: the install and the `mcu_flasher` jobs need
  it. If you removed it by hand, add it back ([FEATURES.md](FEATURES.md#device-config)).
- More pictures: [the wires from the front](img/two-wires-angle.jpg),
  [the board from below](img/board-bottom.jpg). The board, its pins and what differs between the
  three names: [HARDWARE.md](HARDWARE.md#avatto-zdms16-2).
- Picture credits: the board picture with CN2 is by divadiow
  ([elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html), not
  covered by this repository's license); the drawing of the Zigbee module is from
  tuya-zigbee-switch's
  [ZTU front view](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/diagrams/telink/ZTU_front.png).
