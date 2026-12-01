# Open Dimmer: project status

The state of the project for contributors: what is released and tested, the datapoints, how to
build and release, and what is open. Users start from the [README](../README.md) and the
[install guides](INSTALL.md). What the dimmer does, setting by setting, is in
[FEATURES.md](FEATURES.md).

Last updated: 2026-12-01.

> [!CAUTION]
> **The board is not isolated from the mains.** Never connect a programmer, a computer or an earthed
> oscilloscope while it is on the mains. Disconnect the mains and wait a minute before SWD work.
> A `SIM=1` build never goes on the mains.

## Contents

- [Terms](#terms)
- [At a glance](#at-a-glance)
- [Datapoints](#datapoints)
- [Development](#development)
- [Open items](#open-items)

## Terms

| Term | Meaning |
|---|---|
| Module | the whole dimmer, as it sits in the wall box |
| Dimmer chip, MCU | the PY32F002A on the main board; runs Open Dimmer |
| Zigbee module, ZTU | the Tuya ZTU (TLSR8258) radio module; runs the Zigbee firmware (the fork) |
| The two wires | the SWD link soldered from the Zigbee module's pads D3 / D7 to the dimmer chip's CN2 pads |
| App | Open Dimmer itself, updated over Zigbee |
| Bootloader | installs every app update; written only over SWD and stays |
| Settings ring | the 2 KB of flash where the dimmer chip keeps its settings |
| Hidden flash | the dimmer chip's 12 KB of flash above the 20 KB its maker guarantees; bootloader v3 uses it |
| DP | Tuya datapoint, the dimmer chip's interface to the Zigbee module |

## At a glance

| | |
|---|---|
| Release | **2.2.8**, build 1300 |
| Size | app 14 276 of 14 336 bytes in the app area and 1 028 of 12 288 in the hidden flash; bootloader v3 3 628 of 4 096 bytes |
| Bootloader checksum | v3: CRC-32 `0xA2B67F8C` (health DP 136); v2 of the releases before 2.2.8: `0x7D215316` |
| Zigbee firmware | fork [`patapovich/tuya-zigbee-switch`](https://github.com/patapovich/tuya-zigbee-switch), branch `home-dimmer`; CI builds the OTA images on `home-dimmer_build` for every change. What 1.2.0 brought: its [changelog](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/changelog_home_dimmer.md#120-03256f29-2026-12-01-carries-open-dimmer-228) |

The Zigbee firmware carries the newest release. It installs Open Dimmer over the two soldered
wires and updates a dimmer chip that runs an older Open Dimmer; it never writes over a dimmer
chip with stock firmware without the wires.

**Tested on hardware:**

- two-wire install on a stock module, also with power cuts in every install phase;
- updates over Zigbee with both channels lit; a power cut in the middle recovered;
- bootloader rewrite over the two wires; re-flash with an SWD programmer keeping the settings;
- bootloader probe, rescue, button and link watchdog;
- Zigbee Scenes and wall switch bindings;
- bootloader v3 and the hidden flash, also written over the two wires to a module on v2, which
  then fetched the app at once;
- the SWD programmer script's install of 2.2.8 (bootloader v3, the image's end in the hidden
  flash) over a module that ran Open Dimmer, with the settings sector kept;
- two-wire install on a dimmer chip without read protection (a `_TZE204_o9gyszw2`);
- conversion from the stock Zigbee firmware that keeps the network (no Permit join);
- lamp compensation and a custom curve on a measured LED lamp;
- wall switch and Zigbee commands at the same moment (on, off and taps within 50 ms, taps and a
  double tap during a fade, a level command right after a wall switch on, an off during a hold);
- network reset by wall switch presses (the presses given over SWD);
- Zigbee firmware 1.2.0 (the 1 MB layout): both updates from the public builds 1.1.3-d903f5ea
  and 1.1.3-d983b68a, an interrupted move, the two-wire install and the bootloader update from v2
  to v3, and the stock conversion on one bench module whose stock firmware had been written back
  over SWS (see [Open items](#open-items) 9). Details: the fork's
  [updating.md](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/updating.md#avatto-zdms16-2-two-updates-to-120);
- the Tuya TS110E `_TZ3210_3mpwqzuu` (no Open Dimmer in it, the Zigbee firmware alone): five
  modules converted over the air from the stock firmware and now on 1.2.0, four of them in daily
  use with LED lamps and push buttons.

Not yet tested: see [Open items](#open-items).

## Datapoints

DPs 1..14 are the stock ones and keep their meaning; the rest are Open Dimmer's. "a / b" is
channel 1 / channel 2.

### Per channel

| DP | What | Values |
|---|---|---|
| 1 / 7 | on | on, off |
| 2 / 8 | level | – |
| 3 / 9 | min | physical conduction limit, for every curve as with the stock firmware |
| 4 / 10 | switch type | 0 toggle, 1 state, 2 momentary |
| 5 / 11 | max | as min |
| 6 / 12 | countdown | auto-off in s, up to a day; not saved; 0 when an off ends it |
| 101 / 102 | dimming curve | 0 linear, 1 led, 2 led_soft (default), 3 incandescent, 4 led_deep, 5 led_deeper, 6 custom (2.2.8: the table of DPs 174..179, led_soft until it is set) |
| 103 / 104 | power-on | – |
| 105 / 106 | wall switch gesture (report) | 1 single, 2 double, 3 triple, 4 hold, 5 release, 6 press (fast press) |
| 150..154 / 155..159 | fade and hold | fade on ms, fade off ms, fade-off slow zone %, hold ms, hold slow zone %; the slow zones are % of the channel's min..max (2.2.8; before: of 0..1000), defaults 15 / 25 |
| 160 / 161 | transition | ms, for the network changes of the next second; not saved |
| 162 / 163 | wall switch mode | 0 normal, 1 detached (only reports), 2 off |
| 164 / 165 | level after a power cut | 0: the last level; else that level. The Zigbee firmware maps `current_level_startup` onto it (its `previous`, 255, is 0 here) |
| 166 / 167 | identify | blink for that many s; 0 stops; not saved |
| 168 / 169 | start boost | ms, steps of 50, up to 750 |
| 170 / 171 | fast press | in detached mode a momentary press is reported at once |
| 172 / 173 | lamp compensation | value units at the min, steps of 4, up to 252; 0: none (2.2.8) |
| 174..176 / 177..179 | custom curve (2.2.8) | raw, 6 little-endian u16 each: the 17 points of the curve (below) |

During a hold the level is reported every 0.5 s.

The custom curve is 17 outputs 0..10000 at 0, 1/16 .. 1 of min..max. The three DPs of a channel
carry points 0-5, 6-11 and 12-16; the sixth value of the last DP is unused. The table is used
when it starts at 0, ends at 10000 and never falls (else led_soft). It is saved with the
settings (the record's extension) and is in the dump; a write is answered with the part as
kept.

### Module wide

| DP | What | Values |
|---|---|---|
| 14 | power-on, both channels | written: both; reported: channel 1's |
| 110..123 | diagnostics | DIAG / MEASURE builds only |
| 130..135 | health, 3 s after the Zigbee module asked who we are (its start or ours), then every 2 min | uptime min, reset cause (RCC_CSR >> 24), lock losses, ignored edges, settings saves, UART receive losses |
| 136 | bootloader checksum | CRC-32 of the boot sector |
| 137 | boot word at start | tries, probe answer time, rescue / button / link flags; bits 24 / 25 settings ring layout ([BOOTLOADER.md](BOOTLOADER.md) sections 1 and 9) |
| 138 | die temperature | °C, about ±10 °C absolute |
| 139 | die temperature calibration | – |
| 180 | wall switch options, both channels (2.2.8) | bits set = off (0, all on, the default): 0 / 1 a long press from off does not rise from the min (on at its level, the hold goes on from there), 2 / 3 a double tap does not take the light to full; written as mask << 8 \| bits; saved, in the first dump frame |
| 181 | network reset presses (2.2.8) | 0..255: that many closures of one wall switch, each within 10 s of the first, send the leave and pairing request (below). 0: never; 1..7 act as 8. Not saved: 8 at every start, in the first dump frame; the Zigbee firmware writes its `multi_press_reset_count` |

The network reset by presses (DP 181) counts any switch type, in the normal or the detached
mode, never a switch set off. The request is command 0x03, as the stock dimmer firmware sends
it at its fixed 8 presses; the switch's channel blinks 3 s.

Besides the DPs, Open Dimmer adds four Tuya serial commands. They are frame command bytes, not
DP ids (0xA0..0xA3 are not DPs 160..163): update notify, update block, update result and
identity ([BOOTLOADER.md](BOOTLOADER.md)).

## Development

### Where things are

| Path | What |
|---|---|
| `src/`, `boot/` | the app and the bootloader |
| `tests/` | host tests (`make test`, with the bootloader harness) |
| `tools/` | image and release tools; `swd/` SWD programmer install; `ha/` Zigbee2MQTT / Home Assistant helpers |
| `tools/sniffer/` | Zigbee channel sniffer (ADALM-Pluto + GNU Radio, hourly pcaps) and its MAC-level analysis ([README](../tools/sniffer/README.md)) |
| `tools/sws/` | reading a Telink Zigbee module's flash over SWS with a Raspberry Pi Debugprobe ([README](../tools/sws/README.md)) |
| `docs/` | the user guides (listed in the [README](../README.md)); for contributors [HARDWARE.md](HARDWARE.md) (the boards and their pins), [BOOTLOADER.md](BOOTLOADER.md) (design record) and [stock-firmware-analysis.md](stock-firmware-analysis.md) |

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

A new version goes to further modules only after a test module has run it and taken an update
over Zigbee from it. Before a changed Zigbee2MQTT converter is deployed: the checks in
[tools/ha/README.md](../tools/ha/README.md#before-deploying-a-changed-converter).

## Open items

What is still open. What was fixed is in the [changelog](../CHANGELOG.md) and the Zigbee firmware's
[changelog](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/changelog_home_dimmer.md).

| # | Item | State |
|---|---|---|
| 1 | 60 Hz mains | untested on hardware: everything so far ran at 230 V / 50 Hz |
| 2 | SWD programmer path: `install.sh`'s option reload on a stock module | never run (the steps by hand have) |
| 3 | The light coming back as it was after a watchdog reset or a fault of the dimmer chip | host tests only |
| 4 | Long trial: read the health DPs 131, 132, 133 and 135 now and then | ongoing |
| 5 | Fade and hold defaults | settle after more use |
| 6 | Zigbee firmware, two-wire install: the fixed paths of `abort`, a second `install` after the read protection was removed, and a second power cut during the option bytes | simulator tests only; bench tests on a spare module open |
| 7 | Untested AVATTO names ([INSTALL-ZDMS16-UNTESTED.md](INSTALL-ZDMS16-UNTESTED.md)): the 1-channel ZDMS16-1 (own `DM1` image of the Zigbee firmware) and the ZDMS16-2 names `_TZE204_fjms2pi9` / `_TZE284_fjms2pi9`, offered by the OTA index | open: no module converted. The board and the dimmer firmware of the 1-channel dimmer's Wi-Fi version say the ZDMS16-1 is the ZDMS16-2's board without the second MOSFET. Wanted: a conversion report, then Open Dimmer on a ZDMS16-1 |
| 8 | Experimental TS110E names ([INSTALL-TS110E-EXPERIMENTAL.md](INSTALL-TS110E-EXPERIMENTAL.md)): three 2-gang look-alikes, three 1-gang names and the two klt names, offered by the opt-in index only | open: no module converted or opened |
| 9 | ZDMS16-2 conversion from stock straight to Zigbee firmware 1.2.0, keeping a live pairing | on 1.2.0 tested on one bench module whose stock firmware had been written back over SWS: the conversion and the take-over of the network worked, but that module's link key with the coordinator was out of date. The link key of a live stock pairing carried over has been seen only on builds before 1.2.0. The fallback is in the install guide: **Permit join** |
