# Installing Open Dimmer on an AVATTO ZDMS16-2

> [!NOTE]
> A **ZDMS16-1** (1 channel) or a ZDMS16-2 that pairs as `_TZE204_fjms2pi9` / `_TZE284_fjms2pi9`
> is untested: read [other-boards.md](other-boards.md) before step 1.

1. [Zigbee firmware over the air](#1-zigbee-firmware-over-the-air), from Zigbee2MQTT.
2. [Two wires](#2-solder-two-wires) soldered inside the module.
3. [Close and power on](#3-close-and-power-on): Open Dimmer installs itself.

The module has two chips: the **Zigbee module** (ZTU), the small board with the antenna, and
the **dimmer chip** (PY32) on the main board. The two wires let the Zigbee module install Open
Dimmer on the dimmer chip. With an SWD programmer (e.g. ST-Link or a Raspberry Pi Pico) instead of the wires:
[INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md).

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

   It lists the fork's dimmers only: the ZDMS16-2, the untested names of
   [other-boards.md](other-boards.md) (a ZDMS16-1 or a `fjms2pi9` name: read that page first)
   and the Tuya TS110E `_TZ3210_3mpwqzuu` ([INSTALL-TS110E.md](INSTALL-TS110E.md)).
   Other tuya-zigbee-switch devices in the same network:
   [merge the indexes](#other-tuya-zigbee-switch-devices).
2. **Converter.** With it, Zigbee2MQTT shows the conversion as an ordinary update for every
   module of the index's names in the network: also a **ZDMS16-1** or a `fjms2pi9` module
   (untested: [other-boards.md](other-boards.md) first) and a TS110E `_TZ3210_3mpwqzuu`. It is
   one-way: start it only on the module you mean to convert. Download `switch_custom.js` from
   [zigbee2mqtt/converters](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zigbee2mqtt/converters)
   into the `external_converters/` folder of the Zigbee2MQTT data directory (next to
   `configuration.yaml`; create the folder if needed).
3. **Restart** Zigbee2MQTT.
4. **Update.** OTA page → check for updates on the dimmer → update.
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
([1 MB flash layout](#1-mb-flash-layout)), which has no `mcu_flasher`: check for updates and
update once more before step 3. Only the normal build installs Open Dimmer through the wires.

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
| No `mcu_flasher` settings after the transition build | They come back with the second update (the normal build): [1 MB flash layout](#1-mb-flash-layout). |
| `mcu_flasher_status` "kept" (error 16) after `abort` or a second `install` | The install had already removed the chip's read protection, so the chip may be without firmware and the install stays armed. Switch the module off for a few seconds and on again: it goes on. |

The automatic install runs once per module, at the first power-up that sees the wires; a
module that already runs Open Dimmer is left alone. A `device_config` written by hand gets
`SWD3D7;` once with the update: if you remove it later, add it back.

## Updates

Update the Zigbee firmware over the air as usual. It carries Open Dimmer and updates the dimmer
chip by itself while the light is off: 70 seconds after it was switched off (or after the Zigbee
firmware started, if it was off already), a day later at the latest. The install takes a few
seconds and keeps the light dark, then the light comes back as it was. An update cut short is
fetched again, and a version that fails to start three times in a row gets another image the
Zigbee firmware carries installed (an older one too). The wires stay in the module.

**From 2.2.7 or older to 2.2.8:** 2.2.8 needs the dimmer chip's bootloader v3, and a bootloader
is written only over the wires. A module whose Open Dimmer was installed by a Zigbee firmware
build before `1.1.3-d903f5ea` has v2 and keeps its Open Dimmer version until it gets v3. The
sign: `mcu_version` still shows 2.2.7 or older a day after the Zigbee firmware update. (The
read-only job `survey_full` of `mcu_flasher` also tells it: its status ends with
`bootloader v2` or `bootloader v3`.)

1. Update the Zigbee firmware to the current build (1.2.0 or later). From a build before 1.2.0
   that is two updates in a row ([1 MB flash layout](#1-mb-flash-layout)): do both first, the
   step between (`1.2.0-ebfc1d3d`) has no `mcu_flasher`. Then download `switch_custom.js` again,
   restart Zigbee2MQTT and **Reconfigure** the device.
2. Set the device option `mcu_flasher` to `show`.
3. Write `update_bootloader` to `mcu_flasher_confirm`, then within 60 s set `mcu_flasher` to
   `update_bootloader`. The light goes dark for a few seconds while the bootloader is written:
   keep the power on.
4. ✅ `mcu_flasher_status` says the job is done and shows `bootloader v3`; the new bootloader
   fetches 2.2.8 at once (no power cycle) and `mcu_version` shows 2.2.8 a minute later.

Until then the module works as before on its version, with one limit: the repair after failed
starts and the button rescue cannot install the 2.2.8 the Zigbee firmware carries (it is too
large for v2).

A module installed with an SWD programmer and no wires stays on its version for now: the
programmer script cannot write v3 yet ([INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md)).

### 1 MB flash layout

The Zigbee firmware moved from the Zigbee module's 512 KB flash layout to its 1 MB layout, which
leaves room for later fixes. A module that runs an earlier build of the Zigbee firmware gets two
updates in a row, both over the air as usual:

1. **The transition build** (`…-to1m.zigbee`). Zigbee2MQTT offers it to every module on the old
   layout. At its first start-up it moves the module's network, settings, bindings and scenes to
   the new layout: the module stays paired and no Permit join is needed. That start-up takes a
   few seconds longer; the lights stay as they are.
2. **The normal build.** After the transition Zigbee2MQTT offers the normal builds again: update
   once more. There is no way back to the old layout.

The transition build shows as `1.2.0-ebfc1d3d`. When the module is back, check for updates
again and install the build offered. Then download `switch_custom.js` again, restart
Zigbee2MQTT, **Interview** and **Reconfigure** the device. Do the second update soon. More, and
what was tested: the fork's
[two updates to 1.2.0](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#avatto-zdms16-2-two-updates-to-120).

Between the two updates the dimmer works as before, Open Dimmer updates included. Only the
wire install (`mcu_flasher`) and `update_bootloader` wait for the second update.

A conversion from the Tuya stock firmware (step 1) needs no transition: it takes the new layout
in one update.

The new layout needs a Zigbee module with 1 MB of flash. On a module that already runs the
fork's firmware this can be checked before the first update: read attribute `65365` of `genBasic`,
endpoint 1 (the Dev console, or publish `{"read":{"cluster":"genBasic","attributes":[65365]}}` to
`zigbee2mqtt/<device name>/set` and look for `Read result of 'genBasic'` in Zigbee2MQTT's log).
The third byte must be `20` (1 MB), as in `[2,0,20,...]`. With `19` (512 KB) do not update, and
please open an issue.

Do not set an image type in the Zigbee firmware's config string (the `i<n>` token) on a ZDMS16-2:
the 1 MB layout ignores it, and on the old layout it can make the module take a normal build
without the transition. That build then starts empty (paired again with Permit join); the old
settings stay in flash, unread, until the transition is flashed by hand.

### Button rescue

It reinstalls the version the Zigbee firmware carries; the case stays closed.

1. Power off.
2. Hold the module button (through the case) and power on.
3. Let go within 5 s after the LED lights.

The LED blinks slowly while it waits and fast while it writes. With nothing to install the light
starts after ~30 s.

## Other tuya-zigbee-switch devices

Zigbee2MQTT takes only one override index, and the fork's lists only its own dimmers (the AVATTO
ZDMS16 family and the TS110E `_TZ3210_3mpwqzuu`). The fork's `switch_custom.js` takes the place
of upstream's file of the same name: it is generated from the fork's copy of the device list, so
it also has the other devices that list had at the fork's last merge from upstream (one added
upstream later is missing). If other
devices run tuya-zigbee-switch firmware, merge both indexes into a local file: run this in the
Zigbee2MQTT data directory, set the OTA index option to `ota_index.json`, and run it again for
new releases (needs `curl` and `jq` 1.6+). The file is replaced only when both downloads
succeed.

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
- Picture credits: the board and pinout pictures are by divadiow
  ([elektroda.com topic4066696](https://www.elektroda.com/rtvforum/topic4066696.html), not
  covered by this repository's license); the ZTU drawing is from the fork's
  [ZTU front view](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/diagrams/telink/ZTU_front.png).
