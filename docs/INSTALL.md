# Installing Open Dimmer on an AVATTO ZDMS16-2

> [!NOTE]
> A **ZDMS16-1** (1 channel) or a ZDMS16-2 that pairs as `_TZE204_fjms2pi9` / `_TZE284_fjms2pi9`
> is untested: read [other-boards.md](other-boards.md) before step 1.

1. [Zigbee firmware over the air](#1-zigbee-firmware-over-the-air), from Zigbee2MQTT.
2. [Two wires](#2-solder-two-wires) soldered inside the module.
3. [Close and power on](#3-close-and-power-on): Open Dimmer installs itself.

The module has two chips: the **Zigbee module** (ZTU), the small board with the antenna, and
the **dimmer chip** (PY32) on the main board. The two wires let the Zigbee module install Open
Dimmer on the dimmer chip.

With an SWD programmer (e.g. ST-Link or a Raspberry Pi Pico) instead of the wires:
[INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md). For now that way installs Open Dimmer 2.2.6 and
the module stays on it: the 2.2.8 features need the wires.

Already installed? [UPDATING.md](UPDATING.md).

## Before you start

- [ ] Zigbee2MQTT, with the dimmer paired
- [ ] a fine-tipped soldering iron
- [ ] two thin insulated wires, a few cm long (e.g. 30 AWG wire-wrap)

> [!WARNING]
> **Mains voltage.** The low-voltage side is not isolated from the mains. Disconnect all mains
> wires before you open the module, and close it before you reconnect them.

> [!NOTE]
> Open Dimmer replaces the stock dimmer firmware for good. **Settings go back to defaults:**
> min 20 %, max 100 %, switch type toggle, power-on off. Note yours before you start.

## 1. Zigbee firmware over the air

The module stays closed and keeps working with its stock dimmer firmware.

> [!IMPORTANT]
> **1 MB Zigbee modules only.** The Zigbee firmware uses the Zigbee module's 1 MB flash layout.
> Every ZDMS16-2 seen so far has a 1 MB Zigbee module, but nothing in Zigbee2MQTT shows a stock
> module's flash size: it cannot be checked beforehand. One with 512 KB would hang at the first
> start-up after the update, and only a wired re-flash over SWS could bring it back.

1. **OTA index.** Zigbee2MQTT → Settings → OTA updates → OTA index override file name:

   ```
   https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/home-dimmer_build/zigbee2mqtt/ota/index_router.json
   ```

   It lists the fork's dimmers only. Other tuya-zigbee-switch devices in the same network:
   [merge the indexes](#other-tuya-zigbee-switch-devices).
2. **Converter.** Download `switch_custom.js` from
   [zigbee2mqtt/converters](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zigbee2mqtt/converters)
   into the `external_converters/` folder of the Zigbee2MQTT data directory (next to
   `configuration.yaml`; create the folder if needed).
3. **Restart** Zigbee2MQTT.
4. **Update.** OTA page → check for updates on the dimmer → update.

   > [!IMPORTANT]
   > **One-way, and offered to every dimmer of the fork.** With the index and the converter,
   > Zigbee2MQTT shows the conversion as an ordinary update for each of them in the network: also
   > a ZDMS16-1 or a `fjms2pi9` module (untested: [other-boards.md](other-boards.md) first) and a
   > Tuya TS110E `_TZ3210_3mpwqzuu` ([INSTALL-TS110E.md](INSTALL-TS110E.md)). Start it only on
   > the module you mean to convert.
5. **Wait.** The module can be away up to ~6 minutes with its LED dark; leave the power on. It
   comes back on its own: the new firmware takes the network the factory firmware had (same
   device, same IEEE, no pairing). Do not remove the device from Zigbee2MQTT for this. Only if it
   is still missing after ~10 minutes: Permit join (it then joins as a new device).

   > [!CAUTION]
   > **No power cut while the module is away.** When the download ends, the module restarts
   > and Tuya's own boot loader copies the new firmware into place. A power cut during that
   > copy can make the boot loader write over the whole flash of the Zigbee module, including
   > its calibration, MAC address and keys: the module is then lost, and only a wired
   > re-flash can bring it back (if at all). Do not switch the circuit off, and do not do this
   > step during a thunderstorm or work on the mains.
6. When Zigbee2MQTT shows the model `TS0601-ZDMS16-2` and the build `1.2.0-…`: **Interview**,
   then **Reconfigure** the device.

✅ `mcu_firmware` shows "Tuya (stock)".

If the build shown is `1.2.0-ebfc1d3d`, the module runs the transition build
([UPDATING.md](UPDATING.md#two-updates-to-120)), which has no `mcu_flasher`: check for updates
and update once more before step 3. Only the normal build installs Open Dimmer through the wires.

More detail: the fork's [conversion guide](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#conversion)
(its Permit join step is not needed for this module).

## 2. Solder two wires

1. **Mains off:** disconnect all mains wires, then open the module.
2. **Make room:** bend the Zigbee module carefully aside to reach CN2. It does not need to be
   desoldered.
3. **Find the pads:** D3 and D7 on the Zigbee module, the first two pads at the antenna end of
   the edge with C0, SWS, B6, A0 and A1 (nothing else is connected to them); CN2 on the main
   board, the row of four pads next to the dimmer chip.

   | ZTU: D3 and D7 | Board: CN2 |
   |---|---|
   | ![ZTU front view with D3 and D7 marked](img/ztu-d3-d7-swc-swd.png) | ![The board: CN2 next to the PY32](img/board-cn2-elektroda.png) |

4. **Solder:**

   | ZTU pad | → | CN2 pad |
   |---|---|---|
   | **D3** | → | **SWC** (pad 2) |
   | **D7** | → | **SWD** (pad 1) |

   ![The two wires from the ZTU down to CN2](img/two-wires-side.jpg)

5. **Check:** no solder bridges, and the wires touch nothing else. Bend the Zigbee module back.

## 3. Close and power on

1. Close the module, reconnect it and switch the mains on.
2. Wait about 10 s. The lamps stay dark while Open Dimmer installs.
3. **Reconfigure** the device in Zigbee2MQTT.
4. Set your settings again. A push button needs switch type **momentary**.

✅ `mcu_firmware` shows "Open Dimmer", `mcu_version` 2.x.y, and the Open Dimmer settings appear
per channel: dimming curve, power-on behaviour, fade and hold times, wall switch gestures as
`action`.

`power_on_behavior` is now one per channel: update automations that use the shared one.

## Troubleshooting

| Problem | Do |
|---|---|
| `mcu_firmware` "power-cycle the module to install Open Dimmer" | The wires were there before step 1. Switch the module off for a few seconds and on again. |
| `mcu_firmware` still "Tuya (stock)" | Set the device option `mcu_flasher` to `show` and read `mcu_flasher_status`. |
| `mcu_flasher_status` "no answer (wires? power?)" | Mains off, check the two joints. |
| Light and wall switch dead after a failed install | The failed attempt leaves the dimmer chip stopped. Switch the module off for a few seconds and on again. |
| Start the install again | Set the device option `mcu_flasher` to `show`. Write `install` to `mcu_flasher_confirm`, within 60 s set `mcu_flasher` to `install`, power-cycle the module when the status asks for it. |
| Power cut during the install | Switch on again: it goes on or starts over by itself. |
| No `mcu_flasher` settings after the transition build | They come back with the second update (the normal build): [UPDATING.md](UPDATING.md#two-updates-to-120). |
| `mcu_flasher_status` "kept" (error 16) after `abort` or a second `install` | The install had already removed the chip's read protection, so the chip may be without firmware and the install stays armed. Switch the module off for a few seconds and on again: it goes on. |

The automatic install runs once per module, at the first power-up that sees the wires; a
module that already runs Open Dimmer is left alone. A `device_config` written by hand gets
`SWD3D7;` once with the update: if you remove it later, add it back.

## Updates

Later updates come over the air and the module stays closed: the Zigbee firmware carries Open
Dimmer and updates the dimmer chip by itself while the light is off. The steps are in
[UPDATING.md](UPDATING.md), with the two special cases: the two updates from a Zigbee firmware
build before 1.2.0, and the bootloader v3 that Open Dimmer 2.2.8 needs.

## Button rescue

It reinstalls the version the Zigbee firmware carries; the case stays closed.

1. Power off.
2. Hold the module button (through the case) and power on.
3. Let go within 5 s after the LED lights.

The LED blinks slowly while it waits and fast while it writes. With nothing to install the light
starts after ~30 s.

## Other tuya-zigbee-switch devices

Only needed if other devices in the network run upstream tuya-zigbee-switch firmware.

- **Converter:** the fork's `switch_custom.js` takes the place of upstream's file of the same
  name. It also covers upstream's devices as of the fork's last merge from upstream; a device
  added upstream after that is missing.
- **OTA index:** Zigbee2MQTT takes one override index, and the fork's lists only its own dimmers
  (the AVATTO ZDMS16 family and the TS110E `_TZ3210_3mpwqzuu`). Merge the two into a local file:
  run the script below in the Zigbee2MQTT data directory (needs `curl` and `jq` 1.6+), set the
  OTA index override to `ota_index.json`, and run it again for new releases. The file is
  replaced only when both downloads succeed.

```
curl -fsSL -o ota_upstream.json https://raw.githubusercontent.com/romasku/tuya-zigbee-switch/refs/heads/main/zigbee2mqtt/ota/index_router.json &&
curl -fsSL -o ota_fork.json https://raw.githubusercontent.com/patapovich/tuya-zigbee-switch/refs/heads/home-dimmer_build/zigbee2mqtt/ota/index_router.json &&
jq -s '(.[1] | map(.manufacturerName[]?)) as $m
       | [.[0][] | select(any(.manufacturerName[]?; IN($m[])) | not)] + .[1]' \
  ota_upstream.json ota_fork.json > ota_index.json.new &&
mv ota_index.json.new ota_index.json
```

## Notes

- Open Dimmer needs the fork's Zigbee firmware. Under the stock Zigbee firmware it is safe (the
  wall switch works) but has no Zigbee control or updates: do step 1 without re-pairing or
  resetting the module first.
- More pictures: [the wires from the front](img/two-wires-angle.jpg),
  [the board from below](img/board-bottom.jpg), [dimmer chip pinout and CN2](img/dms16-pinout-elektroda.png).
  The board, its pins and what differs between the three names: [HARDWARE.md](HARDWARE.md).
- Picture credits: the board and pinout pictures are by divadiow
  ([elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html), not
  covered by this repository's license); the ZTU drawing is from the fork's
  [ZTU front view](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/diagrams/telink/ZTU_front.png).
