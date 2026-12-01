# Changelog

Short, user-facing summary per release. The release notes on GitHub are taken from here
(`tools/changelog.py`); a release without a section for its version is refused. A new version
of the Zigbee firmware that carries Open Dimmer gets a short section too.

## Zigbee firmware 1.2.0 (2026-12-01)

Not an Open Dimmer release: the Zigbee firmware got a new version (build `1.2.0-03256f29`, it
carries Open Dimmer 2.2.8). The full list: the fork's
[changelog](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/changelog_home_dimmer.md).

- **Tuya TS110E 2-gang** (`_TZ3210_3mpwqzuu`, ZH-Z06) is supported: one update over the air, no
  soldering. Its dimmer chip keeps its stock firmware, and the Zigbee module does the fades, holds, curves,
  wall switches and gestures itself, with the settings of a ZDMS16-2 with Open Dimmer as far as
  that hardware allows ([docs/INSTALL-TS110E.md](docs/INSTALL-TS110E.md)).
- **ZDMS16-2: the 1 MB flash layout**, which leaves room for later fixes. From an earlier build
  it takes two updates in a row and there is no way back over the air; the module stays paired
  and keeps its settings ([docs/UPDATING.md](docs/UPDATING.md#two-updates-to-120)).
- **Remotes bound to the light:** a hold can dim like the wall switch does
  (`remote_hold_like_wall_switch`) and a double tap can go to full (`remote_double_tap`), both
  off by default; one channel can follow the other channel's wall switch (`follow`).
- **Battery devices behind the module** keep working: a dead route to a sleeping child is
  reported to the coordinator, which looks for a new one.
- **Reports are acknowledged** and sent again when lost; the module's routes show in
  Zigbee2MQTT's network map.
- Fixes from field reports (the network frame counter is never lowered at start-up, unsecured
  network commands are repaired, the module restarts after it has left a network) and fixes
  from the newer Telink Zigbee SDK.
- Built but untested, for owners who want to try: the 1-channel ZDMS16-1 and the `fjms2pi9`
  names ([docs/INSTALL-ZDMS16-UNTESTED.md](docs/INSTALL-ZDMS16-UNTESTED.md)), and more TS110E names through an opt-in
  index ([docs/INSTALL-TS110E-EXPERIMENTAL.md](docs/INSTALL-TS110E-EXPERIMENTAL.md)). Reports:
  the [board report form](https://github.com/patapovich/open-dimmer/issues/new?template=board_report.yml);
  what is wanted most: [issue #2](https://github.com/patapovich/open-dimmer/issues/2).
- Docs: an install guide per dimmer, [docs/UPDATING.md](docs/UPDATING.md) for updates, and
  report forms for bugs and boards.

## 2.2.8 (2026-11-24)

- Also brings 2.2.7's changes (2.2.7 got no release of its own): the wall switch, the module
  button and the auto-off never take a transition time from the network; a hold from dark let
  go during the start boost leaves the light at its minimum; the health report goes out 3 s
  after the Zigbee module and the dimmer chip made contact.
- Bootloader v3 and the hidden flash: the PY32F002A has 12 KB of flash above its 20 KB that
  Puya does not guarantee. Bootloader v3 takes images up to 26 KB and puts their part past 14 KB
  there, past the settings ring, after it has tested each of those pages on that chip; a chip
  whose hidden flash fails keeps its app. The app's constants now live there. A module needs v3
  for this and later releases; with v2 it keeps the version it has. A module with the two wires
  gets v3 from Zigbee2MQTT ([docs/UPDATING.md](https://github.com/patapovich/open-dimmer/blob/cbb99e9367abc3b5002c04f9c3f27ff4e2e756d1/docs/UPDATING.md#bootloader-v3-for-228)); one
  without them gets it from an SWD programmer. The SWD programmer script
  (`tools/swd/install.sh`) could not write v3 when 2.2.8 came out and installed 2.2.6; since
  December 2026 it writes v3 and this release, after a new run of `tools/swd/make_opt_pack.sh`
  ([docs/INSTALL-PROGRAMMER.md](docs/INSTALL-PROGRAMMER.md)).
- Lamp compensation (a setting per channel, off by default). Some LED lamps give more light
  at the same output after they have been brighter: dimmed down to a level they are brighter
  than when switched on at it, so the bottom of a dim-down never gets as dim as a start from
  dark. With the compensation set, the output is lowered after the light came down, most at
  the minimum, less higher up, and not at all from the level where the conduction time is a
  tenth of a half cycle longer than at the minimum (whatever the maximum). The output is never
  lowered while the level rises or right after the light came on. Set it to the difference at
  the minimum: dim down from bright to the minimum and raise the compensation step by step from
  0 until it looks like the minimum switched on from dark. The level shown does not change.
- A custom dimming curve per channel (`custom`, a table of 17 points written from Zigbee2MQTT
  as `custom_curve`): for a lamp whose light the built-in curves do not spread evenly.
  `tools/custom_curve.py` measures a lamp (an illuminance sensor in Zigbee2MQTT, or a phone's
  light meter) and writes a curve with even perceived steps. The dimmer chip saves the table
  with its settings (a settings record now fills its flash page; an older firmware still reads
  the settings in it, without the table).
- In the slow zones (`hold_slow_zone`, `fade_off_slow_zone`) the speed now follows a curve that
  reaches the full rate smoothly at the top of the zone. Before, the speed rose in a straight
  line and stopped rising abruptly there, which showed as a jump at the end of the slow start of
  a hold from dark. The slow part is a little shorter for the same setting (about 1.7x the full
  rate's time across the zone, was 2.2x): raise the zone a little to keep it as long.
- A long press from off waits at the minimum for 0.7 s before it rises, so letting go just after
  the press became a hold (0.4 s) leaves the light at its lowest; before, it had already risen
  by then.
- A double tap of a momentary wall switch (normal mode) takes the light to its maximum, from
  off and from on. It is decided at the second tap's release, so a tap followed by a hold still
  dims as before, and a third tap is a plain one again.
- Two new settings per channel (DP 180, a bit field of both channels, all on by default):
  whether a long press from off rises from the minimum (off: the light comes on at its level as
  for a tap, and the hold goes on from there), and whether a double tap takes the light to full.
- The two slow zones (`fade_off_slow_zone`, `hold_slow_zone`) are now a share of the channel's
  own range from its minimum to its maximum, not of the whole output scale: "25 %" is the lowest
  quarter of the lamp's range whatever its minimum and maximum, and a zone can no longer be
  wider than the range. The defaults are 15 % and 25 %, the same zones as before on the default
  range. A channel with a narrowed range and its own zone values needs them set again: the old
  value times 1000 / (max - min) on the 10..1000 scale (e.g. 6 on a 276..551 range is now 22).
- Network reset from the wall, as the factory firmware does it: 8 quick closures of one wall
  switch (each within 10 s of the first) ask the Zigbee module to leave and pair again, and the
  switch's light blinks for 3 s. Under the fork's Zigbee firmware the count is its
  `multi_press_reset_count`, 10 by default (0 turns it off; below 8 it is taken as 8, the factory
  count, so quick taps and toggling never reset).
  A toggle switch counts its closures: 10 of them are about 20 flips.
- With lamp compensation, a dim-down from a low level (or a hold down at the minimum) reaches
  the same lowest light as one from above; before, it took a visit up first. Switched on at the
  minimum, the light stays where it starts.
- With the custom curve a wall switch hold of the lit light keeps its rate down to the minimum:
  the curve is already even, so `hold_slow_zone` only gives a hold from dark its slow start.
- A downgrade to an older release keeps every setting except a channel's saved level when its
  compensation was set: that level is taken as the maximum once.

## 2.2.7 (2026-11-21, tagged, no release: its changes came with 2.2.8)

- The wall switch, the module button and the auto-off never take a transition time from the
  network. A level command with a time (Adaptive Lighting's 45 s, for one) left its time
  usable for a second: a switch pressed in that second turned the light off or on over the
  whole time.
- A hold from dark let go during the start boost leaves the light at its minimum. With a boost
  longer than about 0.4 s it was left at full brightness.
- The health report (uptime, reset cause, temperature) goes out 3 s after the Zigbee module
  and the dimmer chip made contact, so a hub sees a restart of either at once; it came a
  minute after the chip's start, and up to 2 min after the module's. That first report now
  has a temperature too.

## 2.2.6 (2026-11-20)

- Smaller app, nothing else changed: 264 bytes freed (13 676 of 14 336 bytes) by building the app
  with less inlining and without switch jump tables, and by computing the linear curve instead of
  keeping a table for it (dim_output already computed it). The bootloader is byte for byte the
  same.

## 2.2.5 (2026-11-20)

- Wall switch hold: the way a hold goes is learnt. A hold right after another (within 2 s)
  still goes the other way; any other hold now takes the way learnt for the brightness it
  starts at (four bands of the range), at first towards the far end as before. Turning a hold
  round at once teaches its band the other way. Before, holds simply alternated, so with an on
  level set by Adaptive Lighting the first hold brightened in the evening. The learnt ways are
  kept over power cuts (in spare bits of the settings record: no format change, and older
  firmware ignores them).

## 2.2.4 (2026-11-20)

- Wall switch hold: the level is reported every 0.5 s while the hold dims (from its hold time
  on; a tap from dark reports none), as the factory MCU does, and once more at the release.
  Home Assistant shows the brightness moving, and the Zigbee module's direct control (lights
  bound to the wall switch) follows the hold instead of jumping after it.

## 2.2.3 (2026-11-19)

- Health: DP 137 bit 25 ("settings ring moved") is also set when there are no settings at all
  (a fresh install, erased settings): nothing an image over 12 KB could overwrite, so the module
  may offer such an update at once instead of after the first saved setting.

## 2.2.2 (2026-11-19)

- Health: the die temperature (DP 138) at every report: the ADC converts continuously (as the
  PY32 SDK's own example); 2.2.0 and 2.2.1 started single conversions, and only the first one
  ran (one temperature, then "none").

## 2.2.1 (2026-11-19)

- Health: meant to give the die temperature at every report; it did not (2.2.2).

## 2.2.0 (2026-11-19)

- Up to 14 KB (after 2.1.14's ring move; needs the v2 bootloader on the module).
- Auto-off: a countdown (DP 6 / 12, s, up to a day) written while on turns the channel off
  after that long; an off cancels it (reported as 0). Not kept over a reset.
- Wall switch mode per channel (DP 162 / 163): normal, detached (the light is the network's, the
  switch only reports its gestures; a toggle or state switch's change as a single) or off. Back
  in normal, a state switch sets the light as it stands.
- Level after a power cut per channel (DP 164 / 165, 0 = the last level).
- Identify (DP 166 / 167, s): the channel blinks, then is as it was.
- Start boost per channel (DP 168 / 169, ms up to 750): coming on from dark at full that long,
  then the level (for LED drivers that need a kick); also before a hold from dark; a transition
  time stays as it is; none when an update or a watchdog reset brings the light back.
- Fast press per channel (DP 170 / 171): in the detached mode a momentary switch's press is
  reported at once (for direct control of other devices), hold and release as before, no
  double / triple on that channel.
- Health: the MCU die temperature (DP 138, degC) and the chip's factory calibration of its
  sensor (DP 139), so the spread between chips can be seen. No protection is built on it yet.

## 2.1.14 (2026-11-19)

- Transition time: a Zigbee transition (Home Assistant's `transition`) makes the change take
  exactly that long at one even rate, on, off and level alike (DPs 160 / 161, with a Zigbee
  firmware that sends them); without one the fade settings apply as before.
- The settings ring moves to the sector's upper half (2 KB), so later versions can be up to
  14 KB: the settings are found where they were and copied up once; health DP 137 bit 25 says
  when that is done (bit 24: the new layout).
- Built with link-time optimization: 384 bytes smaller, same behaviour.

## 2.1.13 (2026-11-19)

- Bootloader v2 (build 300 of the app, the first with a build number). It is installed over SWD
  only (`tools/swd/install.sh`); on the old bootloader this app runs as before, without the
  points marked v2.
- v2: at power-on the module takes a newer build the Zigbee firmware carries, even if the
  running app cannot take updates; the light comes as soon as the Zigbee firmware answers, after
  ~3 s if it does not.
- v2: an app that keeps crashing (3 starts in a row that never confirm themselves) gets 30 s
  windows in which any other carried image is installed, older ones included. Holding the
  module button while the power comes (pressed through the insulated case, never opened on
  mains) forces such a window.
- v2: link watchdog. If the Zigbee firmware sends nothing for 30 min, the app restarts (at
  most every ~4 h, only after every channel has been off and no switch used for a minute) and
  checks for a newer build; the light state stays, the wall switch is not read for up to ~3 s
  (longer while a newer build is being installed).
- Updates go by build number with a Zigbee firmware that knows it, by version byte otherwise.
- Health: DP 136 (bootloader sector CRC) and DP 137 (boot word: probe time, rescue, button,
  written, stuck and link flags, tries).

## 2.1.12 (2026-11-18)

- After a watchdog, fault or update restart the light comes back as it was (on/off and level);
  only a second such restart within a minute, or a real power cut, follows the power-on setting.
- Wall switch hold: a network "on" no longer ends a hold, a hold ends by itself if the input
  sticks, the level a hold picks is saved, the first hold after a start goes down from a bright
  level.
- Min and max writes keep the level inside the range.
- Zero-cross tracker: the acceptance window applies while locking too and is narrower once
  locked, so a noise pulse cannot start conduction at the wrong moment.
- Settings: one flash page per save attempt; a worn page is skipped instead of blocking saves.
- Health: UART receive losses as DP 135, wider counters, uptime in minutes (no wrap).
- Diagnostics and measurement builds no longer get replaced by an update offer.
- 928 bytes less flash (own memset/memcpy, unsigned maths), same behaviour.

## 2.1.11 (2026-11-18)

- Channels without saved settings start with the `led_soft` dimming curve.

## 2.1.10 (2026-11-17)

- Fade and hold times in milliseconds stay right on 60 Hz mains (rates follow the measured
  half period).

## 2.1.9 (2026-11-17)

- Hold slows down near the minimum only when going down or when it started from dark.
- Channels without saved settings start with the `led` dimming curve; health report every
  2 minutes.

## 2.1.8 and earlier (2026-11-17)

- First releases: phase control with curves (linear, led, led_soft, incandescent, led_deep,
  led_deeper), min/max as physical limits, per-channel power-on, fade and hold settings, wall
  switch gestures, module button for both channels, health report, update over Zigbee through
  the Zigbee firmware.
