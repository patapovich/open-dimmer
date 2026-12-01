# Features and settings

Everything the AVATTO ZDMS16-2 does with Open Dimmer and this project's Zigbee firmware (the
fork [patapovich/tuya-zigbee-switch](https://github.com/patapovich/tuya-zigbee-switch)), and
every setting Zigbee2MQTT shows for it, with its values and default. This page describes Open
Dimmer **2.2.8** and the Zigbee firmware that carries it (build `1.2.0` and later). How to
install: [INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md). The Tuya TS110E has the same settings
without Open Dimmer: see the TS110E column of [At a glance](#at-a-glance).

The names are Zigbee2MQTT's. A setting **per channel** exists once for each channel: Zigbee2MQTT
shows it on the endpoints `l1` and `l2`, and MQTT and Home Assistant name it `<name>_l1` and
`<name>_l2` (for example `fade_on_time_l1`). The others are **per device**.

## Contents

- [At a glance](#at-a-glance)
- [Light and brightness](#light-and-brightness)
- [Transitions and fades](#transitions-and-fades)
- [Dimming curves and lamp fitting](#dimming-curves-and-lamp-fitting)
- [Wall switch](#wall-switch)
- [Gestures (actions)](#gestures-actions)
- [Direct control (bindings)](#direct-control-bindings)
- [Scenes and groups](#scenes-and-groups)
- [Power cuts and restarts](#power-cuts-and-restarts)
- [Auto-off and identify](#auto-off-and-identify)
- [Network](#network)
- [Updates and install](#updates-and-install)
- [Diagnostics](#diagnostics)
- [Zigbee2MQTT device options](#zigbee2mqtt-device-options)
- [Device config](#device-config)
- [With the stock dimmer firmware](#with-the-stock-dimmer-firmware)
- [Recipes](#recipes)

## At a glance

The **ZDMS16-2 needs** column (and **Needs** under [Diagnostics](#diagnostics)) says what a
feature needs:

| Needs | Meaning |
|---|---|
| Zigbee firmware | this project's Zigbee firmware; works with the stock dimmer firmware too |
| Open Dimmer | Open Dimmer on the dimmer chip, 2.2.6 or later; what came later is marked (2.2.8) in the text |
| 2.2.8 | Open Dimmer 2.2.8 or later. A module whose dimmer chip still has bootloader v2 keeps the Open Dimmer version it has until it gets v3 ([UPDATING.md](UPDATING.md#bootloader-v3-for-228)) |

Zigbee2MQTT shows the Open Dimmer settings once the module has identified the dimmer chip as
Open Dimmer (`mcu_firmware`); the device option `open_dimmer_settings` changes that
([Device options](#zigbee2mqtt-device-options)).

| Area | Feature | Setting or command | ZDMS16-2 needs | TS110E |
|---|---|---|---|---|
| Light | Two dimmable lights | `state`, `brightness` | Zigbee firmware | yes (255 output levels) |
| Light | The lamp's range, the slider spread over it | `min_level`, `max_level` | Zigbee firmware | yes |
| Light | The level the light comes on at | `on_level`, `on_level_local` | Zigbee firmware; `on_level_local`: Open Dimmer | yes |
| Light | A brightness set while off, kept for the next on | `execute_if_off` | Zigbee firmware (shown with the Open Dimmer settings) | yes |
| Light | Remotes that dim by move, step and stop | Level Control commands | Zigbee firmware | yes |
| Fades | Exact transition times | `transition`, `brightness_fade_time` | Open Dimmer | yes |
| Fades | Fade on and off, a slow end of the fade off | `fade_on_time`, `fade_off_time`, `fade_off_slow_zone` | Open Dimmer | yes |
| Curves | Dimming curves for LED and incandescent lamps | `dimming_curve` | Open Dimmer | yes |
| Curves | A curve measured for the lamp | `custom_curve` | 2.2.8 | yes |
| Curves | Lamp compensation | `lamp_compensation` | 2.2.8 | yes |
| Curves | Start boost for LED drivers | `start_boost` | Open Dimmer | yes, with a level and a fade of its own (`start_boost_level`, `start_boost_fade`) |
| Wall switch | Toggle, state or momentary switch | `switch_type` | Zigbee firmware | yes |
| Wall switch | Hold dimming speed and its slow zone | `hold_time`, `hold_slow_zone` | Open Dimmer | yes |
| Wall switch | The hold learns which way you want | – | Open Dimmer | yes |
| Wall switch | A long press from off rises from the minimum | `long_press_from_off` | 2.2.8 | yes |
| Wall switch | Double tap to full brightness | `double_tap_full` | 2.2.8 | yes |
| Wall switch | Normal, detached or off | `switch_mode` | Open Dimmer | yes |
| Wall switch | One channel goes along with the other's wall switch | `follow`, `follow_on_level`, `follow_off_level` | Zigbee firmware (shown with the Open Dimmer settings) | yes |
| Gestures | Single, double, triple, hold, release as actions | `action` | Open Dimmer | yes |
| Gestures | A press reported at once | `fast_press` | Open Dimmer | yes |
| Direct control | Bound lights and groups follow the wall switch | Bind, source endpoint 3 / 4 | Zigbee firmware; detached mode: Open Dimmer | yes |
| Direct control | What goes to the bound lights | `bind_mode`, `double_press_action`, `triple_press_action` | Open Dimmer | yes |
| Direct control | A bound remote's hold and double tap work as the wall switch's | `remote_hold_like_wall_switch`, `remote_double_tap` | Zigbee firmware (shown with the Open Dimmer settings) | yes |
| Scenes | Zigbee Scenes, 16 per module | `scene_store`, `scene_recall`, ... | Zigbee firmware | yes |
| Groups | Zigbee groups | Zigbee2MQTT groups | Zigbee firmware | yes |
| Power | Power-on behaviour | `power_on_behavior` | Zigbee firmware (both channels together); per channel: Open Dimmer | yes |
| Power | Power-on level | `current_level_startup` | Open Dimmer | yes |
| Power | Back as it was after a restart | – | Open Dimmer | yes, after a restart of the module |
| Timers | Auto-off | `countdown` | Open Dimmer | yes |
| Timers | Identify | `identify` | Open Dimmer | yes |
| Network | Network reset by wall switch presses | `multi_press_reset_count` | 2.2.8 (stock dimmer firmware: a fixed 8) | yes |
| Network | Module button | – | Open Dimmer | yes |
| Network | Conversion from the stock firmware keeps the network | `factory_identity` | Zigbee firmware | yes |
| Network | State reports are acknowledged, and sent again when lost | – | Zigbee firmware | yes |
| Network | Battery devices that talk through the module: a waiting message is announced, a dead route back to them is reported | – | Zigbee firmware | yes |
| Network | The module's routes show in Zigbee2MQTT's network map | – | Zigbee firmware | yes |
| Updates | Zigbee firmware over the air | Zigbee2MQTT OTA | Zigbee firmware | yes |
| Updates | Open Dimmer installed and updated by the Zigbee firmware | `mcu_flasher`, ... | Zigbee firmware and the two wires | – (the stock dimmer firmware stays) |
| Updates | A failed update repairs itself; button rescue | – | Open Dimmer | – |
| Diagnostics | Versions, health of the dimmer chip | `mcu_*` | Zigbee firmware; health: Open Dimmer | `mcu_version` is the built-in dimmer's (1.0.0); no health values or temperature |
| Diagnostics | Whether the module's own network commands are secured | `nwk_command_security` | Zigbee firmware | yes |

The **TS110E** column is the Tuya TS110E 2-gang dimmer (`_TZ3210_3mpwqzuu`): its dimmer chip
keeps its stock firmware, and the Zigbee firmware does all of this itself, so nothing there
needs Open Dimmer. Where it differs from the tables below: `fade_on_time`, `fade_off_time` and
`hold_time` go up to 60 s, `hold_time` is the time over `min_level`..`max_level`, and it has
`mcu_ramp` (the dimmer chip's own ramp), `start_boost_level` and `start_boost_fade`. Its
defaults and the rest:
[the TS110E page](https://github.com/patapovich/tuya-zigbee-switch/blob/home-dimmer/docs/ts110e.md).
The rest of this page describes the ZDMS16-2.

## Light and brightness

Each channel is a dimmable light (`state`, `brightness`). Brightness 1..254 is spread over the
channel's `min_level`..`max_level`, so the whole slider does something.

Two terms on this page: **the lamp's range** is `min_level`..`max_level`, and **the output
scale** is the dimmer's whole output, 0..100 %.

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `min_level` | channel | 1..254 | 51 | The lowest output, where the lamp still gives steady light. Brightness 1 is this. Kept in the dimmer chip. With Open Dimmer it is a physical limit, the same for every curve. A change keeps the current level inside the range. |
| `max_level` | channel | 1..254 | 254 | The highest output. Brightness 254 is this. |
| `on_level` | channel | 1..255 | 255 | The brightness the light comes on at, from an On command or the wall switch. 255: the level it had. |
| `on_level_local` | channel | 1..255 | 255 | The brightness the wall switch brings the light on at, kept apart from `on_level`. 255: as `on_level`. |
| `execute_if_off` | channel | `true`, `false` | `false` | `true`: a brightness change without on/off while the light is off sets the brightness it comes on at, and the light stays off. `false`: such a change is ignored while off. |

- Both on levels are kept by the module, so the wall switch needs no round trip through the
  network to use them.
- If the wall switch turns the light on within 5 s after it turned it off (tapped off and on
  again), the light comes back at the level it had, whatever `on_level` says. After an off from
  the network the on level applies as usual.
- Remotes that dim by holding a button (Move, Step, Stop) are followed at the remote's rate; Open
  Dimmer moves smoothly between the remote's steps. A Stop stops the light where it is, also in
  the middle of a transition.
- The dimmer takes mains of 40..70 Hz: its timing follows the measured half period. Only 50 Hz
  has been tested on hardware.

## Transitions and fades

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `fade_on_time` | channel | 0..10 s | 0.95 s | Fade from dark to full when switched on; a lower level takes its share of it. Also a plain On from the network (no brightness). |
| `fade_off_time` | channel | 0..10 s | 0.95 s | Fade from full to dark when switched off. |
| `fade_off_slow_zone` | channel | 0..100 % | 15 % | Switching off, the fade slows down to an even end in this lowest part of the channel's `min_level`..`max_level`. The light then stays at the minimum for 80 ms and goes dark. Before 2.2.8: a share of the whole output scale, default 12 %. |
| `brightness_fade_time` | channel | 0..60 s; preset `default` = 2 s | 2 s | Fade of brightness changes from the network while the light is on, as the time over the lamp's whole range: a smaller change is quicker. The preset `default` writes 2 s, the module's own default. |

A **transition time** (Home Assistant's `transition`, or the device option `transition`) wins:
the change takes exactly that long at one even rate, on, off and level alike. 0 is at once. The
device option does not apply to a plain on (no brightness), which takes `fade_on_time`.
Without one the fades above apply: `fade_on_time` from dark, `fade_off_time` to off,
`brightness_fade_time` while lit.

The wall switch, the module button and the auto-off always take the fades above, never a
transition time from the network (2.2.8).

A change of brightness during a running fade (a slider dragged) is timed from where the light
is, so the speed stays even.

## Dimming curves and lamp fitting

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `dimming_curve` | channel | see below | `led_soft` | How the level turns into output. |
| `custom_curve` | channel | 17 numbers | empty | The table of the `custom` curve. |
| `lamp_compensation` | channel | 0..63 | 0 (off) | For LED lamps that are brighter dimmed down than switched on at the same level. |
| `start_boost` | channel | 0..0.75 s | 0 (none) | Coming on from dark, full output this long, then the brightness. |

The curves:

| `dimming_curve` | For |
|---|---|
| `led_soft` | gentle; suits most LED lamps (the default) |
| `led` | even perceived steps (CIE lightness) |
| `led_deep`, `led_deeper` | more room at the dim end, for LED lamps that get bright soon above their minimum |
| `incandescent` | filament and halogen lamps |
| `linear` | as the stock firmware: the conduction time follows the level |
| `custom` | (2.2.8) a table measured for the lamp (`custom_curve`); acts as `led_soft` until the table is set |

**Custom curve** (2.2.8): 17 outputs 0..10000 at 0, 1/16 .. 1 of the lamp's range,
comma-separated; 0 first, 10000 last, never falling. `tools/custom_curve.py` measures a
lamp with an illuminance sensor or a light meter and writes it: [CUSTOM-CURVE.md](CUSTOM-CURVE.md).
The dimmer chip saves the table with its settings. Set `min_level` and `max_level` before you
measure. With the custom curve a hold of the lit light keeps its rate down to the minimum (the
curve is already even); `hold_slow_zone` then only slows the start of a hold from dark.

**Lamp compensation** (2.2.8): some LED lamps give more light at the same output after they have
been brighter, so the bottom of a dim-down never gets as dim as a start from dark. With the
compensation set, the output is lowered after the light came down: most at the minimum, less
higher up, and not at all from the level where the conduction time is a tenth of a half cycle
longer than at the minimum. The output is never lowered while the level rises or right after
the light came on. The level shown does not change. One step of the value is 0.4 % of the
output scale (63 is about a quarter of it). To set it: dim down from bright to the
minimum and compare with the minimum switched on from dark; change the compensation step by step
(a higher value: darker after a dim-down) until the two look the same. Keep it as small as
does the job: with more than the lamp needs, the same level is visibly darker coming down than
going up, and the dim end jumps when the level changes direction. A lamp that will not come on
at a low level needs `start_boost`, not this.

**Start boost**: for LED drivers that need a kick to start. The boost also comes before a hold
from dark. It does not change a transition time. A hold from dark let go during the boost
leaves the light at its minimum (2.2.8). There is no boost when a restart of the dimmer chip
brings the light back.

## Wall switch

Each channel has a wall switch input (S1, S2).

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `switch_type` | channel | `toggle`, `state`, `momentary` | `toggle` | `toggle`: a rocker switch, every flip toggles. `state`: a rocker switch, its position is on or off. `momentary`: a push button, a tap toggles and a hold dims. |
| `switch_mode` | channel | `normal`, `detached`, `off` | `normal` | `normal`: the switch switches and dims the light. `detached`: the light only follows the network, the switch only reports its gestures (and drives bound lights). `off`: the switch is ignored. |
| `hold_time` | channel | 0.1..10 s | 3.3 s | The pace of a momentary switch's hold: this long for the whole output scale 0..100 %, so a hold across a narrowed `min_level`..`max_level` takes its share of it (plus the slow zone). |
| `hold_slow_zone` | channel | 0..100 % | 25 % | A hold slows down in this lowest part of `min_level`..`max_level`, to pick a very dim level: going down, and rising from dark. Before 2.2.8: a share of the whole output scale, default 20 %. |
| `long_press_from_off` | channel | `true`, `false` | `true` | (2.2.8) A long press while off. `true`: the light comes on at its minimum, waits there 0.7 s and rises while held, so it can be let go at any level from the lowest. `false`: it comes on at its level as for a tap, and the hold dims from there. |
| `double_tap_full` | channel | `true`, `false` | `true` | (2.2.8) `true`: two short taps of a momentary switch (normal mode) take the light to `max_level`, from off and from on. `false`: each tap toggles. |
| `fast_press` | channel | `true`, `false` | `false` | Detached mode, momentary switch: a press is reported at once as the action `press` ([Gestures](#gestures-actions)). |

**Momentary switch** (normal mode):

- A tap from off turns the light on at the press, to its on level. A tap while lit turns it off
  at the release.
- A hold (a press of 0.4 s or more) of the lit light dims it at the pace of `hold_time`, slower
  in the slow zone. The release stops it at once and saves the level. During a hold the level is
  reported every 0.5 s, so Home Assistant follows it. Bound lights get a move command instead
  ([Direct control](#direct-control-bindings)).
- Which way a hold goes:
  - The first hold goes towards the far end of the lamp's range.
  - A hold that starts within 2 s of the end of the last hold goes the other way (a
    correction).
  - Any other hold goes the way learnt for the quarter of the range it starts in.
  - Learning: a hold let go within 1.2 s and followed at once by a correction went the wrong
    way, so that quarter learns the opposite way. A quarter whose way was just confirmed needs
    two such misses. A hold taken to the end of the range counts as right.
  - The learnt ways survive power cuts.
- A hold from off: see `long_press_from_off`.
- A double tap: the first tap acts as usual, the second (within 0.4 s of the first's release)
  takes the light to `max_level`. A tap followed by a hold still dims; a third tap is a plain tap
  again.
- A hold ends by itself after 2 × `hold_time` + 2 s, so a stuck switch cannot dim for ever.

**Toggle switch**: every change toggles. **State switch**: on while closed; set at once when
the type is changed to it, and when the mode goes back to normal. At every start of the dimmer
chip (normal mode) the light follows the state switch's position, whatever `power_on_behavior`
says.

All switch types:

- A momentary or toggle switch already closed at power-up is no press.
- The S1 input stays low about 0.1 s after a release, so a very fast double tap on it can merge
  into one press in hardware.

### One channel following the other

The module does this itself, at once, with no round trip through the network:

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `follow` | channel | `none`, or the other channel: `l2` on channel 1, `l1` on channel 2 | `none` | When the other channel is switched on at its wall switch, this channel goes to `follow_on_level`. When the other channel is switched off at its wall switch, or its auto-off ends, this channel goes to `follow_off_level`. Holds of that wall switch and commands from the network are not followed. |
| `follow_on_level` | channel | 1..254 | 254 | The brightness this channel goes to when the channel it follows is switched on at its wall switch. |
| `follow_off_level` | channel | 0..254 | 0 | The brightness it goes to when that channel goes off at its wall switch or its auto-off ends. 0: off. Above 0 it also comes on if it was off (a night light). |

## Gestures (actions)

The wall switch's gestures come to Zigbee2MQTT as the device's `action`:

| `action` | When |
|---|---|
| `single_l1`, `double_l1`, `triple_l1` | one, two or three taps, each started within 0.4 s of the last release; sent 0.4 s after the last release (more than three: nothing) |
| `hold_l1` | a press became a hold (0.4 s); taps just before it are dropped |
| `release_l1` | the end of a hold |
| `press_l1` | a press, at once (`fast_press` in detached mode) |

`_l2` for channel 2.

- A momentary switch reports its gestures in the normal and the detached mode. A toggle or state
  switch reports only in the detached mode, every change as `single`.
- In the normal mode the light acts on every press too. If an automation uses `double_l1`, set
  `double_tap_full` to `false`, or the light also goes to full.
- With `fast_press` there is no single, double or triple on that channel; hold and release as
  before.
- The stock dimmer firmware reports no gestures.

## Direct control (bindings)

Each channel's wall switch has an endpoint of its own: **3** for channel 1 and **4** for
channel 2 (Dimmer Switch, with On/Off, Level Control and Scenes clients). Lights and groups bound
to it follow the wall switch without the coordinator.

To bind in Zigbee2MQTT: the module's **Bind** tab, source endpoint 3 (or 4), the target device's
endpoint or a group, clusters `genOnOff` and `genLevelCtrl` (and `genScenes` for a scene
recall).

What the bound lights get:

| Wall switch | Normal mode | Detached mode (Open Dimmer) |
|---|---|---|
| on, off | On, Off | – |
| tap (single), `press` | – | Toggle |
| hold | a move in the hold's direction at its speed; when the hold ends, a stop and a move to the level it ended at | moves up and down by turns (the first up; a single tap starts again at up), 50 levels a second (or the channel's Level Control `defaultMoveRate`, if one was written) |
| release | – (the end of the hold: the row above) | Stop |
| double tap | follows the light (to full with `double_tap_full`) | `double_press_action` (default: `full`) |
| triple tap | – | `triple_press_action` (default: `none`) |

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `bind_mode` | channel | `auto`, `off`, `mirror`, `remote` | `auto` | What goes to the bound lights: the values are in the table below. |
| `double_press_action` | channel | `none`, `full`, `off`, `scene_1`, `scene_2` | `full` | What a double tap sends to the bound lights when the gestures drive them. `scene_1` / `scene_2`: Recall Scene 1 / 2 of the group the Scenes binding goes to ([Scenes](#scenes-and-groups)). |
| `triple_press_action` | channel | as `double_press_action` | `none` | The same for a triple tap. |

| `bind_mode` | What goes to the bound lights |
|---|---|
| `auto` | By the wall switch mode, as in the table above. |
| `off` | Nothing. |
| `mirror` | Only what follows the light (the normal column), in any mode. In the detached mode the wall switch does not change the light, so only the module button is passed on. |
| `remote` | Only the gestures (the detached column), also in the normal mode, where the channel acts too. In the normal mode that needs a momentary switch (a toggle or state switch reports no gestures there). |

- On, Off, Toggle and the move to a level are sent with an acknowledgement and sent again if a
  bound device misses one; groups get them without. A move and a stop are sent once (a late
  repeat would move again).
- Only what the dimmer does by itself is passed on (the wall switch, the module button, a double
  tap to full; not the end of an auto-off), never a command from the network, so two modules
  bound to each other cannot loop.
- Nothing goes out without a binding. The light entities stay as they are.
- With the stock dimmer firmware the normal mode works; `bind_mode` and the actions are not
  shown.

### A remote or switch bound to this light

The other way round: the commands of a remote or switch bound to this light are followed as
they come. Two settings, off by default, make a simple remote work as the wall switch does:

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `remote_hold_like_wall_switch` | channel | `true`, `false` | `false` | For a remote or switch with one button for both ways, whose holds only alternate up and down. The light picks the way of the hold itself, by the wall switch's rules without the learning: from off it comes on at the minimum and goes up; at or near the minimum up, at or near the maximum down; within 2 s of the last hold's end the other way; else towards the far end. A hold down stops at the minimum and the light stays on. The release stops it, and the speed is the remote's. Leave it off for a remote with separate up and down buttons. |
| `remote_double_tap` | channel | `true`, `false` | `false` | For a remote or switch that sends a Toggle per tap: two Toggles within 0.5 s take the light to full, as the wall switch's double tap. With it on, every Toggle that switches the light off acts 0.5 s later (it waits for a second one), also a toggle from Home Assistant or Zigbee2MQTT. |

Both need Zigbee firmware 1.2.0 or later. The transition build `1.2.0-ebfc1d3d` of the two
updates to 1.2.0 ([UPDATING.md](UPDATING.md#two-updates-to-120)) does not have them. A module
paired on an older build shows them after a **Reconfigure** in Zigbee2MQTT.

## Scenes and groups

Each channel (endpoints 1 and 2) can be in Zigbee groups and has the Zigbee Scenes cluster.
Zigbee2MQTT's scene commands work on a channel and on a group: `scene_store`, `scene_add`,
`scene_recall`, `scene_remove`, `scene_remove_all` (and the frontend's scene controls).

- A scene keeps each channel's on/off state and brightness.
- A recall fades in the scene's transition time. A scene without one (a new one stored with
  `scene_store`, or one added without `transition`) fades with the channel's own fade settings.
  A `scene_store` over an existing scene keeps that scene's time.
- 16 scenes per module, for both channels and all groups together, kept over power cuts.
- A group's scenes go when the channel leaves the group; all scenes go when the module leaves
  its network.
- If Zigbee2MQTT offers no scenes for the module, re-interview it once (a module interviewed
  before scenes existed).

Examples (MQTT; the same in the frontend):

```text
zigbee2mqtt/<group>/set        {"scene_store": {"ID": 1, "name": "Evening"}}
zigbee2mqtt/<group>/set        {"scene_recall": 1}
zigbee2mqtt/<device>/l1/set    {"scene_add": {"ID": 2, "name": "Night", "state": "ON", "brightness": 30, "transition": 3}}
```

**A scene from the wall switch**: bind the wall switch's endpoint (3 or 4) with `genScenes` to
a group, store scene 1 or 2 in that group, and set `double_press_action` (or
`triple_press_action`) to `scene_1` or `scene_2`. The gestures drive bound lights in the detached
mode (`bind_mode` auto) or with `bind_mode` remote ([Recipes](#recipes)). A Scenes binding to a
device instead of a group recalls that device's own scene (group 0).

## Power cuts and restarts

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `power_on_behavior` | channel (Open Dimmer); device (stock dimmer firmware) | `off`, `on`, `previous` | `off` | Whether the channel comes on when the power comes back. `previous`: as it was. |
| `current_level_startup` | channel | 0..255, presets `minimum` (0), `previous` (255) | `previous` | The brightness after a power cut: 1..254 that brightness, 0 the minimum, 255 the one it had. Whether it comes on is `power_on_behavior`. |

- After a restart of the dimmer chip alone (a watchdog reset, a fault, an update) the light comes
  back as it was, on/off and level. A second such restart within a minute, a power cut or a
  brown-out follow the power-on settings.
- After a restart, the module reports each channel only when it knows that channel's state, so
  Zigbee2MQTT never sees a false off.

## Auto-off and identify

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `countdown` | channel | 0..86400 s | 0 (none) | Written while on, the channel turns off after this long. Any off ends it (reported as 0). |
| `identify` | device | `identify` | – | Blinks the lamps of the module for 3 s, then they are as they were. |

- The Zigbee command On with timed off sets the auto-off too; the longer time wins.
- An auto-off survives a restart of the dimmer chip (the module writes the rest of the time
  again, or turns the light off if the time has passed); a power cut ends it.

## Network

| Setting | Per | Values | Default | What it does |
|---|---|---|---|---|
| `multi_press_reset_count` | device | 0..255 | 10 | That many closures of one wall switch, each within 10 s of the first, make the module leave its network and pair again; the switch's light blinks for 3 s. 0: never. 1..7 act as 8. |

- **Network reset from the wall** (2.2.8): any switch type, in the normal or the detached mode;
  never a switch whose `switch_mode` is off. A toggle switch counts its closures: 10 closures
  are about 20 flips. The stock dimmer firmware counts its own fixed 8 and ignores the setting.
  Open Dimmer before 2.2.8 has no network reset from the wall switch (the module button only).
- **Module button**: a press toggles both channels (any on: all off). Held for 3 s or more, the
  module leaves its network and pairs again, except a hold that began in the first 10 s after a
  power-up (that one is taken for a late rescue press). Held while the power comes: the button
  rescue ([Updates and install](#updates-and-install)).
- **Conversion from the stock firmware** keeps the network: the module comes back in it after the
  conversion, no re-pairing. It also remembers what it was from the factory, its manufacturer
  name and the version of its stock dimmer firmware: `factory_identity`
  ([Diagnostics](#diagnostics)).

## Updates and install

- **Zigbee firmware**: over the air from Zigbee2MQTT, through the fork's OTA index and converter
  ([INSTALL-ZDMS16-2.md, step 1](INSTALL-ZDMS16-2.md#1-zigbee-firmware-over-the-air)).
- **Open Dimmer install**: two wires soldered once from the Zigbee module to the dimmer chip;
  the Zigbee firmware then installs Open Dimmer by itself at the next power-up
  ([INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md)). Without the wires: an SWD programmer
  ([INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md)).
- **Open Dimmer updates** come with the Zigbee firmware, which carries the newest release. The
  dimmer chip is updated while its light is off: 70 s after it was switched off (or after the
  Zigbee firmware started, if it was off then). A light that stays on is updated after a day
  anyway. The update takes a few seconds and keeps the light dark, then the light is as it was
  ([UPDATING.md](UPDATING.md)).
- **A failed update repairs itself**: an update cut short (a power cut) is fetched again. A
  version that fails to start three times in a row is replaced by another image the Zigbee
  firmware carries (an older one too); the image that failed is not written again. A dimmer
  chip that still has bootloader v2 cannot take 2.2.8 this way (too large for v2), nor by the
  button rescue: give it v3 first.
- **Bootloader v3**: 2.2.8 and later need it; a module that has v2 gets it over the two wires
  from Zigbee2MQTT ([UPDATING.md](UPDATING.md#bootloader-v3-for-228)).
- **Button rescue**: hold the module button while the power comes, and the version the Zigbee
  firmware carries is installed if it differs from the one on the chip; with nothing to install
  the light starts after ~30 s ([INSTALL-ZDMS16-2.md](INSTALL-ZDMS16-2.md#button-rescue)).
- **Link watchdog**: if the Zigbee firmware sends nothing for 30 min, the dimmer chip restarts
  and checks for a newer build: at most every ~4 h, only after every channel has been off and
  no switch used for a minute. The light stays as it is.

The two-wire link has three settings of its own on the **Exposes** tab. They appear when the
device option `mcu_flasher` is `show` ([Device options](#zigbee2mqtt-device-options)). The
option and the first setting share a name: the option takes `hide` or `show`, the setting takes
the name of a job.

| Setting | What it does |
|---|---|
| `mcu_flasher` | Starts a job: the jobs are in the table below. |
| `mcu_flasher_confirm` | A writing job runs only if its name was written here within the last 60 s. |
| `mcu_flasher_status` | The state and result of the last job. |

| Job | Writes | What it does |
|---|---|---|
| `survey_dp` | no | Reads the debug port's id. |
| `survey_full` | no | Reads the dimmer chip's identity, option bytes and checksums. |
| `update_bootloader` | yes | Writes the bootloader if it differs. `update_bootloader_force` writes it always. |
| `install` | yes | Takes a dimmer chip with stock firmware to Open Dimmer: erases its firmware and settings. |
| `abort` | no | Stops a running job, or drops one that waits for the next power-up. An install cut short after it began erasing is kept until the dimmer chip runs again. |

## Diagnostics

| Name | What it shows | Needs |
|---|---|---|
| `mcu_firmware` | Open Dimmer or the stock (Tuya) firmware of the dimmer chip; while not Open Dimmer, also an install that waits for a power cycle, runs or failed | Zigbee firmware |
| `mcu_version` | The dimmer chip's firmware version | Zigbee firmware |
| `mcu_build` | Open Dimmer's build number. One version can have several builds; the module updates the dimmer chip when the firmware it carries is a newer build | Open Dimmer |
| `factory_identity` | What the module was from the factory: the manufacturer name of its stock Zigbee firmware and the version of its stock dimmer firmware (for example `_TZE284_jtbgusdc, MCU 1.0.7`) | Zigbee firmware |
| `mcu_uptime` | Time since the dimmer chip's last start | Open Dimmer |
| `mcu_reset_cause` | Why it last started: power (power-up or brown-out), software (an update or a fault), watchdog, pin | Open Dimmer |
| `mcu_zero_cross_losses` | Times it lost its lock on the mains zero cross since its start | Open Dimmer |
| `mcu_uart_rx_losses` | Bytes from the Zigbee module it lost since its start | Open Dimmer |
| `mcu_temperature` | The dimmer chip's die temperature, about ±10 °C absolute (nothing acts on it) | Open Dimmer |
| `nwk_command_security` | Whether the network commands the module sends itself (link status, route discovery) are secured: the values are in the table below | Zigbee firmware |
| `mcu_settings_ring_moved` | Its settings are in the flash area of 2.1.14 and later, so larger versions can be installed | Open Dimmer |

| `nwk_command_security` | Meaning |
|---|---|
| `secured` | The normal state. |
| `repaired_at_start`, `repaired_at_join` | The commands were unsecured, which other routers drop, and the module repaired it. Shown until its next restart. |
| `unsecured` | A network without network security. |
| `tc_link_key_stale` | The coordinator answered none of the last 3 devices that tried to join through this module, most likely because it no longer has the module's trust centre link key. It ends at the next answer. If devices still cannot join through the module, pair the module again. |

The health values (`mcu_uptime`, `mcu_reset_cause`, `mcu_zero_cross_losses`,
`mcu_uart_rx_losses`, `mcu_temperature`) come a few seconds after a restart of the dimmer chip
or the Zigbee module (2.2.8). After that Zigbee2MQTT gets new values about every 10 min: the
dimmer chip sends them every 2 min, and the Zigbee firmware passes on every fifth report.

## Zigbee2MQTT device options

Device options are set on the device's **Settings (specific)** tab in Zigbee2MQTT.

| Option | Values | Default | What it does |
|---|---|---|---|
| `open_dimmer_settings` | `auto`, `show`, `hide` | `auto` | The Open Dimmer settings. `auto`: shown once the module has identified the dimmer chip as Open Dimmer. `show`: always. `hide`: never. Zigbee2MQTT rebuilds the entities when it restarts or this option changes. |
| `transition` | seconds | empty | A transition time for every brightness change and off from Zigbee2MQTT and Home Assistant; one in the message wins. A plain on still takes `fade_on_time`. Empty: the module's fades. 0: at once. |
| `mcu_flasher` | `hide`, `show` | `hide` | Shows the settings of the two-wire link ([Updates and install](#updates-and-install)). |

## Device config

`device_config` (with `device_config_ext` for its overflow) is the module's configuration
string, `jtbgusdc;TS0601-ZDMS16-2;DM2;M;SWD3D7;` on this module. Leave it as it is. `SWD3D7;`
is the two-wire link on the pads D3 and D7: the install and the `mcu_flasher` jobs need it. A
module whose config had no such token got it once with the update that made the link the
default; a token removed by hand later stays removed.

## With the stock dimmer firmware

The Zigbee firmware runs with the stock dimmer firmware too, before Open Dimmer is installed or
without it. Then it gives:

- the two lights with `min_level`, `max_level`, `on_level` and `switch_type`;
- one `power_on_behavior` for both channels;
- Zigbee Scenes and groups;
- direct control in the normal mode (bound lights follow on, off and hold);
- updates over the air and the conversion that keeps the network, `factory_identity`;
- `mcu_firmware` and `mcu_version`.

The stock dimmer firmware fades by itself: transition times are not used. It reports no
gestures and resets the network at its own fixed 8 presses. `execute_if_off`, `follow` with its
two levels, `remote_hold_like_wall_switch` and `remote_double_tap` work too (the module does
them itself), but they are shown only with `open_dimmer_settings` set to `show`.

## Recipes

**Night level from the wall switch.** Set `on_level_local` to a low level: the wall switch
brings the light on dim, while `on_level` (and so an On from the network) stays as it is. A
double tap still takes it to full.

**The wall switch drives other lights only.** Set `switch_mode` to detached: the channel's own
light follows only the network. Bind the wall switch's endpoint (3 or 4) to the lights or a group
(`genOnOff`, `genLevelCtrl`). A tap toggles them, a hold dims them, a double tap takes them to
full. The gestures still come to Zigbee2MQTT as actions.

**The wall switch drives its own light and others.** Leave `switch_mode` normal and `bind_mode`
auto, and bind the wall switch's endpoint to the other lights: they follow its on, off and hold.

**A scene on a double tap.** Make a group with the lights, set them as you want them and store
scene 1 in the group (`scene_store`, ID 1). Bind the wall switch's endpoint to the group with
`genOnOff`, `genLevelCtrl` and `genScenes`. With a momentary switch, set `bind_mode` remote
(the channel still acts on the presses; set `double_tap_full` to `false` if its own light
should not go to full) and `double_press_action` to `scene_1`. A toggle or state switch reports
no double tap, so this needs a momentary switch.

**An LED lamp that flickers or does not start low.** Raise `min_level` until the lowest level is
steady. A lamp that starts only from a brighter level: a small `start_boost` (0.05 s steps),
raised until it starts from dark every time. A lamp that gets bright soon above its minimum:
`led_deep` or `led_deeper`, or measure a `custom` curve. A lamp whose dim-down ends brighter
than its start from dark: `lamp_compensation`.
