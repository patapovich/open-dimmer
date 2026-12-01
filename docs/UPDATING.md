# Updating an AVATTO ZDMS16-2

For a module that already runs this project's Zigbee firmware. A new install:
[INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md). The Tuya TS110E: [INSTALL-TS110E.md](INSTALL-TS110E.md#later-updates).

- [A normal update](#a-normal-update)
- [Two updates to 1.2.0](#two-updates-to-120): from a Zigbee firmware build before 1.2.0
- [Bootloader v3 for 2.2.8](#bootloader-v3-for-228): when `mcu_version` stays below 2.2.8

## A normal update

1. Download `switch_custom.js` again from
   [zigbee2mqtt/converters](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zigbee2mqtt/converters)
   and restart Zigbee2MQTT.
2. **OTA** page → check for updates on the dimmer → update.
3. **Reconfigure** the device.

Open Dimmer needs no step of its own. The Zigbee firmware carries it and updates the dimmer chip
while the light is off: 70 seconds after it was switched off (or after the Zigbee firmware
started, if it was off already). A light that stays on is updated after a day anyway. The
update takes a few seconds and keeps the light dark, then the light comes back as it was. The
wires stay in the module.

An update cut short is fetched again. A version that fails to start three times in a row is
replaced by another image the Zigbee firmware carries (an older one too).

## Two updates to 1.2.0

From Zigbee firmware 1.2.0 on, the firmware uses the Zigbee module's 1 MB flash layout, which
leaves room for later fixes. A module on a build before 1.2.0 (`1.1.3-…`) gets there with two
updates in a row. It stays paired and keeps its network, settings, bindings and scenes. There
is no way back to the old layout over the air.

### Flash size check

The new layout needs a Zigbee module with 1 MB of flash. Every ZDMS16-2 seen so far has one. On
a 512 KB module the new firmware would stop at its first start, and only a wired flash would
bring the module back.

With the new `switch_custom.js` (step 1 below) the device's page in Zigbee2MQTT shows **Flash
size** among its last fields; in Home Assistant it is a diagnostic sensor. It must say `1 MB`.
With `512 KB: do not update to 1.2.0` do not update, and please
[open an issue](https://github.com/patapovich/open-dimmer/issues). Zigbee2MQTT reads the size
when it starts, and the field's refresh button reads it again. The field goes away once the
update is done.

The module tells its flash size from build `1.1.3-d903f5ea`. On an older build the field stays
empty and there is no check: the update then rests on what has been seen so far, a 1 MB Zigbee
module in every ZDMS16-2.

### The two updates

1. Download `switch_custom.js` again from
   [zigbee2mqtt/converters](https://github.com/patapovich/tuya-zigbee-switch/tree/home-dimmer_build/zigbee2mqtt/converters)
   and restart Zigbee2MQTT.
2. **Check the flash size** (above).
3. **Update.** Zigbee2MQTT offers the transition build first; it shows as `1.2.0-ebfc1d3d`. Its
   first start-up moves everything to the new layout and takes a few seconds longer. The lights
   stay as they are.
4. **Update again.** When the module is back, check for updates and install the build offered.
   Do this soon: the transition build is only the step between.
5. **Interview**, then **Reconfigure** the device.

Between the two updates the dimmer works as before, Open Dimmer updates included. Only the
two-wire install (`mcu_flasher`), `update_bootloader` and the features new in 1.2.0 wait for the
second update.

**Do not skip the transition build.** Do not set an image type with an `i<n>` token in
`device_config` on a ZDMS16-2. On the old layout it can make the module take a normal build
without the transition: that build starts empty (paired again with **Permit join**), and the
old settings stay in flash, unread, until the transition is flashed by hand. The 1 MB layout
ignores the token.

More, and what was tested: the Zigbee firmware's own page,
[two updates to 1.2.0](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#avatto-zdms16-2-two-updates-to-120).

## Bootloader v3 for 2.2.8

Open Dimmer 2.2.8 needs the dimmer chip's bootloader v3, and a bootloader is written only over
SWD: through the two wires or with a programmer. A module whose Open Dimmer was installed by a
Zigbee firmware build before `1.1.3-d903f5ea` has v2 and keeps its Open Dimmer version until it
gets v3. Until then it works as before. One limit: the repair after failed starts and the
[button rescue](INSTALL-ZDMS16-2.md#button-rescue) cannot install the 2.2.8 the Zigbee firmware
carries (it is too large for v2).

**The sign:** `mcu_version` still shows a version below 2.2.8 a day after the Zigbee firmware
update. (The read-only job `survey_full` of `mcu_flasher` also tells: its status ends with
`bootloader v2` or `bootloader v3`.)

1. Update the Zigbee firmware to 1.2.0 or later, both updates if the module is on an older build
   ([two updates to 1.2.0](#two-updates-to-120)): the transition build has no `mcu_flasher`.
2. Set the device option `mcu_flasher` to `show` (the device's **Settings (specific)** tab).
   The settings `mcu_flasher`, `mcu_flasher_confirm` and `mcu_flasher_status` then appear on
   the **Exposes** tab.
3. Write `update_bootloader` to `mcu_flasher_confirm`, then within 60 s choose
   `update_bootloader` in the setting `mcu_flasher`. The light goes dark for a few seconds
   while the bootloader is written: keep the power on.

✅ `mcu_flasher_status` says the job is done and shows `bootloader v3`. The new bootloader
fetches 2.2.8 at once (no power cycle), and `mcu_version` shows 2.2.8 a minute later.

A module installed with an SWD programmer and no wires gets v3 from the programmer: run the
install script again with `IMAGE=release`
([INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md#3-install)). It writes bootloader v3 and the
newest Open Dimmer and keeps the settings.
