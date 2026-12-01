# Open Dimmer: project status

The state of the project for contributors: what is released and tested, the datapoints, the
behaviour, how to build and release, and what is open. Users start from the
[README](../README.md), the [install guide](INSTALL.md) and the [features and
settings](FEATURES.md).

Last updated: 2026-12-01.

> [!CAUTION]
> **The board is not isolated from the mains.** Never connect a programmer, a computer or an earthed
> oscilloscope while it is on the mains. Disconnect the mains and wait a minute before SWD work.
> A `SIM=1` build never goes on the mains.

## Contents

- [At a glance](#at-a-glance)
- [Zigbee firmware 1.2.0](#zigbee-firmware-120)
- [Terms](#terms)
- [Datapoints](#datapoints)
- [Behaviour](#behaviour)
- [Development](#development)
- [Checklists](#checklists)
- [Open items](#open-items)

## At a glance

| | |
|---|---|
| Release | **2.2.8**, build 1300 |
| Size | app 14 276 of 14 336 bytes in the app area and 1 028 of 12 288 in the hidden flash; bootloader v3 3 628 of 4 096 bytes |
| Bootloader checksum | v3: CRC-32 `0xA2B67F8C` (health DP 136); v2 of the releases before 2.2.8: `0x7D215316` |
| Zigbee firmware | fork [`patapovich/tuya-zigbee-switch`](https://github.com/patapovich/tuya-zigbee-switch), branch `home-dimmer`; CI builds the OTA images on `home-dimmer_build` for every change |

The Zigbee firmware carries the newest release. It installs Open Dimmer over the two soldered
wires and updates a dimmer chip that runs an older Open Dimmer; it never writes over a stock
dimmer chip without the wires.

**Tested on hardware:**

- two-wire install on a stock unit, also with power cuts in every install phase;
- updates over Zigbee with both channels lit; a mains cut in the middle recovered;
- bootloader rewrite over the two wires; re-flash with an SWD programmer keeping the settings;
- bootloader probe, rescue, button and link watchdog;
- Zigbee Scenes and wall switch bindings;
- bootloader v3 and the hidden flash, also written over the two wires to a module on v2, which
  then fetched the app at once;
- two-wire install on a factory MCU without read protection (a `_TZE204_o9gyszw2`);
- conversion from the stock Zigbee firmware that keeps the network (no Permit join);
- lamp compensation and a custom curve on a measured LED lamp;
- wall switch and Zigbee commands at the same moment (on, off and taps within 50 ms, taps and a
  double tap during a fade, a level command right after a wall switch on, an off during a hold);
- network reset by wall switch presses (the presses given over SWD);
- Zigbee firmware 1.2.0 (the 1 MB layout): both updates from the public builds 1.1.3-d903f5ea
  and 1.1.3-d983b68a, an interrupted move, the two-wire install and the bootloader update from v2
  to v3, and the stock conversion on one bench module whose stock firmware had been written back
  by wire (the key of a live stock pairing carried over has only been seen on builds before
  1.2.0). Details: the fork's
  [updating.md](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#avatto-zdms16-2-two-updates-to-120).

Not yet tested: see [Open items](#open-items).

## Zigbee firmware 1.2.0

What the fork's 1.2.0 builds bring. The full list: the fork's
[changelog](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/changelog_home_dimmer.md).

- **1 MB flash layout** for the ZDMS16-2's Zigbee module: the Telink SDK's 1 MB layout, which
  raises the firmware's slot from 208 KB (0x34000) to 256 KB (0x40000; 220 KB, 0x37000, usable
  while every build also makes its stock conversion file) and keeps the module's network and
  settings. A one-way move with two updates in a row from an earlier build (a transition build,
  then the normal builds), for Zigbee modules with 1 MB of flash only (every ZDMS16-2 seen so
  far). A conversion from the stock firmware stays one update. Instructions:
  [INSTALL.md](INSTALL.md#1-mb-flash-layout).
- Fixes from field reports: the network frame counter is never lowered at start-up; a module
  whose own network commands went out unsecured repairs itself (new diagnostic
  `nwk_command_security`); the module restarts after it has left a network; the dimmer chip is
  updated by build number (new diagnostic `mcu_build`).
- Fixes backported from the newer Telink Zigbee SDK 4.0.x.
- Attribute reports ask for an acknowledgement, so a report lost on the way is sent again.
- Routing-table requests are answered (Zigbee2MQTT's network map shows the module's routes);
  only the transition build between the two updates leaves that out.
- Bound remotes: `remote_hold_like_wall_switch` and `remote_double_tap` per channel, and one
  channel can follow the other's wall switch (`follow`): [FEATURES.md](FEATURES.md).
- **Tuya TS110E** 2-gang dimmer (`_TZ3210_3mpwqzuu`, ZH-Z06): the Zigbee firmware has a TS110E
  build. That module keeps its factory dimmer chip; the Zigbee module does the fades, holds,
  curves, wall switches and gestures itself, so the dimmer works with the same settings as a
  ZDMS16-2 with Open Dimmer, as far as that hardware allows. Install:
  [INSTALL-TS110E.md](INSTALL-TS110E.md).

**Other modules (built, untested):** the 1-channel AVATTO ZDMS16-1 and the ZDMS16-2 names
`_TZE204_fjms2pi9` / `_TZE284_fjms2pi9` are offered by the default OTA index
([other-boards.md](other-boards.md)); three more two-channel TS110E names, the one-channel
TS110E and the "klt" TS110E images only by the fork's experimental index
([INSTALL-EXPERIMENTAL.md](INSTALL-EXPERIMENTAL.md)). No unit of any of them has been converted:
reports from owners are welcome (see the README).

## Terms

| Term | Meaning |
|---|---|
| Dimmer chip, MCU | the PY32F002A on the main board; runs Open Dimmer |
| Zigbee module, ZTU | the Tuya ZTU (TLSR8258) radio module; runs the fork's Zigbee firmware |
| App | Open Dimmer itself, updated over Zigbee |
| Bootloader | installs every app update; written only over SWD and stays |
| DP | Tuya datapoint, the dimmer chip's interface to the Zigbee module |

## Datapoints

DPs 1..14 are the stock ones and keep their meaning; the rest are Open Dimmer's. "a / b" is
channel 1 / channel 2.

### Per channel

| DP | What | Values |
|---|---|---|
| 1 / 7 | on | on, off |
| 2 / 8 | level | – |
| 3 / 9 | min | physical conduction limit, for every curve as on the stock chip |
| 4 / 10 | switch type | 0 toggle, 1 state, 2 momentary |
| 5 / 11 | max | as min |
| 6 / 12 | countdown | auto-off in s, up to a day; not saved; 0 when an off ends it |
| 101 / 102 | dimming curve | incandescent, led, led_deep, led_deeper, led_soft (default), linear; custom (6, 2.2.8: the table of DPs 174.., led_soft until it came) |
| 103 / 104 | power-on | – |
| 105 / 106 | wall switch gesture (report) | 1 single, 2 double, 3 triple, 4 hold, 5 release, 6 press (fast press) |
| 150..154 / 155..159 | fade and hold | fade on ms, fade off ms, fade-off slow zone %, hold ms, hold slow zone %; the slow zones are % of the channel's min..max (2.2.8; before: of 0..1000), defaults 15 / 25 |
| 160 / 161 | transition | ms, for the network changes of the next second; not saved |
| 162 / 163 | wall switch mode | 0 normal, 1 detached (only reports), 2 off |
| 164 / 165 | level after a power cut | 0: the last level |
| 166 / 167 | identify | blink for that many s; 0 stops; not saved |
| 168 / 169 | start boost | ms, steps of 50, up to 750 |
| 170 / 171 | fast press | in detached mode a momentary press is reported at once |
| 172 / 173 | lamp compensation | value units at the min, steps of 4, up to 252; 0: none (2.2.8) |
| 174..176 / 177..179 | custom curve | raw, 6 little-endian u16 each: points 0-5, 6-11, 12-16 (a sixth: none) of 17 outputs 0..10000 at 0, 1/16 .. 1 of min..max; used when 0 first, 10000 last, never falling (else led_soft); saved with the settings (the record's extension), in the dump, a write answered with the part as kept (2.2.8) |
| 180 | wall switch options (both channels) | bits set = off (0, all on, the default): 0 / 1 a long press from off does not rise from the min (on at its level, the hold goes on from there), 2 / 3 a double tap does not take the light to full; written as mask << 8 \| bits (2.2.8, saved, in the first dump frame) |
| 181 | network reset presses (module wide) | value 0..255: that many closures of one wall switch (any type, normal or detached; never a switch set off), each within 10 s of the first, send the leave and pairing request (0x03), as the stock MCU with its fixed 8; the switch's channel blinks 3 s. 0: never; 1..7 act as 8 (the stock MCU's count). Not saved: 8 at every start, in the first dump frame; the fork's ZTU writes its multi-press reset count (2.2.8) |

During a hold the level is reported every 0.5 s.

### Module wide

| DP | What | Values |
|---|---|---|
| 14 | power-on, both channels | written: both; reported: channel 1's |
| 130..135 | health, 3 s after the module asked who we are (its start or ours), then every 2 min | uptime min, reset cause (RCC_CSR >> 24), lock losses, ignored edges, settings saves, UART receive losses |
| 136 | bootloader checksum | CRC-32 of the boot sector |
| 137 | boot word at start | tries, probe answer time, rescue / button / link flags; bits 24 / 25 settings ring layout ([BOOTLOADER.md](BOOTLOADER.md) section 9) |
| 138 | die temperature | °C, about ±10 °C absolute |
| 139 | its calibration | – |
| 110..123 | diagnostics | DIAG / MEASURE builds only |
| 0xA0..0xA3 | Open Dimmer commands | update notify / block / result, identity |

## Behaviour

**Fades**

- On from dark: starts at min, 950 ms to full.
- Off: 950 ms, slower in the lowest 15 % of min..max, 80 ms at min, then dark.

**Wall switch**

- Momentary: a tap from dark goes quickly to the stored level. A hold from dark rises slowly from
  min. A hold while lit that starts within 2 s of the last one's end goes the other way (a
  correction); any other takes the way learnt for the quarter of min..max it starts in, at first
  towards the far end. A learnt hold let go within 1.2 s and turned round at once was the wrong
  way: that quarter learns the other one (a quarter that was just confirmed needs a second miss).
  A hold taken to the end counts as right. The learnt ways survive a power cut. Slow near min.
  Release stops at once and saves the level. A hold ends by itself after 2 × hold time + 2 s.
- Toggle: every change toggles.
- State: on while closed; set at once when the type changes to it.
- An input closed at power-up is no press.
- The S1 input stays low ~0.1 s after release: a very fast double tap merges in hardware.

**Module button:** a press toggles both channels (any on → all off); held ≥ 3 s it rejoins.

**Restarts:** after a watchdog, fault or update restart the light comes back as it was (an update
keeps it dark for the few seconds the bootloader writes). A second
such reset within a minute, a power cut or a brown-out takes the power-on setting.

**Mains frequency:** the zero-cross tracker takes 40..70 Hz, and the times scale with the half
period.

## Development

### Where things are

| Path | What |
|---|---|
| `src/`, `boot/` | the app and the bootloader |
| `tests/` | host tests (`make test`, with the bootloader harness) |
| `tools/` | image and release tools; `swd/` SWD programmer install; `ha/` Zigbee2MQTT / Home Assistant helpers |
| `tools/sniffer/` | Zigbee channel sniffer (ADALM-Pluto + GNU Radio, hourly pcaps) and its MAC-level analysis ([README](../tools/sniffer/README.md)) |
| `tools/sws/` | reading a Telink Zigbee module's flash over SWS with a Raspberry Pi Debugprobe ([README](../tools/sws/README.md)) |
| `docs/` | [INSTALL.md](INSTALL.md), [INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md), [BOOTLOADER.md](BOOTLOADER.md) (design record), [stock-firmware-analysis.md](stock-firmware-analysis.md), [ZC-DELAY-MEASUREMENT.md](ZC-DELAY-MEASUREMENT.md) |

### Flash layout

| Region | Address | Size |
|---|---|---|
| Bootloader | `0x08000000` | 4 KB |
| App | `0x08001000` | up to 14 KB |
| Settings ring | `0x08004800` | 2 KB |
| Hidden flash (bootloader v3) | `0x08005000` | 12 KB: the image's bytes past 14 KB |

Update rules: [BOOTLOADER.md](BOOTLOADER.md).

### CI

`.github/workflows/ci.yml` runs the host and bootloader tests, the normal, DIAG, MEASURE and SIM
builds, the layout and header checks and a size report. The bench builds (DIAG, MEASURE, SIM)
use no hidden flash and fill the app area: they leave out the network reset by presses, and SIM
also the custom curve.

### Release

1. Bump `FW_VERSION` and `FW_BUILD` (+100 per release) in `src/tuya.h`.
2. Add the version's section to `CHANGELOG.md`.
3. Run `tools/release/release.sh`: it checks, tags, waits for the CI release and carries the
   release into the fork. The fork then builds the OTA images by itself.

Deploy over the air from Zigbee2MQTT, or with `tools/ha/deploy_ota.sh`
(see [tools/ha/README.md](../tools/ha/README.md)).

## Checklists

### Converter change

Before deploying a changed Zigbee2MQTT converter:

- [ ] Dump the exposes (`tools/ha/expose_dump.js`) for an Open Dimmer, a stock and an unknown
      dimmer chip, and diff them against the deployed converter.
- [ ] Check that every other model's definition is unchanged.
- [ ] Snapshot Home Assistant's entity registry before and after the Zigbee2MQTT restart: no
      entity removed, added or renamed unless intended.

### Rollout to further modules

- [ ] The Zigbee firmware first, with the stock dimmer chip still in, one module at a time.
- [ ] Then Open Dimmer (two wires or SWD programmer).
- [ ] A new Open Dimmer version goes to further modules only after a test module has run it
      and taken an update over Zigbee from it.

## Open items

| # | Item | State |
|---|---|---|
| 1 | 60 Hz mains | untested on hardware; the `_TZE204_jtbgusdc` variant runs Open Dimmer at 50 Hz, the `_TZE204_o9gyszw2` one took the install |
| 2 | SWD programmer path: `install.sh`'s option reload on a stock module | never run (the steps by hand have) |
| 3 | Watchdog and fault light restore | host tests only |
| 4 | Long trial: read the health DPs 131, 132, 133 and 135 now and then | ongoing |
| 5 | Fade and hold defaults | settle after more use |
| 6 | Zero-cross delay measurement ([ZC-DELAY-MEASUREMENT.md](ZC-DELAY-MEASUREMENT.md)) | optional |
| 8 | Predictive first hold direction: learnt per quarter of the range from quick reversals | done (2.2.5), tested on hardware |
| 9 | Zigbee firmware: hold reports after the module's wall-switch OnLevel write were held back about 2 s | fixed in the Zigbee firmware (a hold gesture ends the holdoff), tested on hardware |
| 10 | Zigbee firmware: right after a restart it reported the light off before it knew the dimmer chip's state | fixed in the Zigbee firmware (reports wait until every dimmer knows its state), tested on hardware |
| 11 | Download counts: hubs fetched the OTA images as raw files, which GitHub does not count | done: each build's OTA images are release assets of the fork and the OTA index points to them (download counts per asset) |
| 12 | Zigbee firmware: an Open Dimmer update made the light go off and on (the bootloader keeps it dark while it writes) | fixed in the Zigbee firmware: updates wait for the light to be off (a minute after the off, a day at most), tested on hardware |
| 13 | A wall switch, the module button or the auto-off used within a second of a transition time from the network took that time (the light went off or came on over e.g. 45 s) | fixed in 2.2.7 |
| 14 | A hold from dark let go during a start boost longer than 0.4 s left the light at full | fixed in 2.2.7 |
| 15 | Zigbee firmware: the update wait did not run for a light that was off when the module started, a transition to off could outlast it, and an offer could go to a chip in its bootloader | fixed in the Zigbee firmware (70 s after the off or the module's start, offers only to a running app), tested on hardware |
| 16 | Zigbee firmware: a level command during a wall switch hold held the hold's level back for 3 s; Stop did not stop a transition and Move / Step started from its end; an auto-off countdown was lost when the dimmer chip restarted | fixed in the Zigbee firmware; the hold and Stop / Move / Step tested on hardware, the countdown in the simulator only |
| 17 | Zigbee firmware, two-wire install: `abort` or a second `install` after the read protection was removed dropped the install; a second power cut after one during the option bytes could end it; a taken-up install wrote the bootloader without identifying the chip | fixed in the Zigbee firmware (simulator tests: the usual install paths send the same SWD traffic as before); bench tests of the changed paths on a spare module open |
| 18 | SWD programmer script: cannot write a release that uses the hidden flash (2.2.8 on); installs 2.2.6, whose bootloader v2 keeps the module there | open |
| 19 | Untested boards ([other-boards.md](other-boards.md)): the 1-channel ZDMS16-1 (own `DM1` image of the Zigbee firmware) and the ZDMS16-2 names `_TZE204_fjms2pi9` / `_TZE284_fjms2pi9`, offered by the OTA index | open: no unit converted; first: photos of a ZDMS16-1 (MCU marking, CN2, Q2), then the conversion with the factory dimming firmware, then Open Dimmer |
