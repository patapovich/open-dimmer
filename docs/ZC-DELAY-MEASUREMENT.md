# Measuring the zero-cross detector's delay (optional)

What is measured: how far the edge on PA4 (the zero-cross detector) lags the true zero crossing
of the mains. It matters only at the very dimmest level, because the conduction time is counted
from the edge, not from the true zero. Dimming works without this measurement: it is for the
record.

## Safety

- The board is not isolated from the mains. No wire, probe, oscilloscope or computer is
  connected to the board while the mains is on.
- The measurement is fully isolated: a phototransistor watches the module's LED, and the mains
  reference comes from a separate transformer. Neither touches the board.
- The phototransistor must not touch the board or any live part. Keep it outside the case at
  the LED, or tape it onto the plastic case over the LED hole.

## What you need

- A small mains transformer with an AC output (e.g. a 9..12 V AC plug-in transformer), not a DC
  power supply.
- A phototransistor (e.g. a BPW85), a 1 kΩ resistor and 3..5 V from a battery or the
  oscilloscope's own output.
- A two-channel oscilloscope. An earthed one is fine here, because nothing is connected to the
  board.

## Firmware

The LED follows PA4 only in the diagnostics build (`make DIAG=1`, version 2.0.14 by default).
That build declines every update the Zigbee firmware offers, so it stays on the module whatever
version the Zigbee firmware carries. Flash it over SWD with the mains disconnected (the probe
goes on an unpowered board only), in the repository's directory:

```
make DIAG=1 flash-all
```

If `flash-all` refuses the image for its size, write `build-diag/zdms16_py32_full.bin` with
`tools/swd/install.sh` (`IMAGE=<file>`, see [INSTALL-PROGRAMMER.md](INSTALL-PROGRAMMER.md)).

Zigbee2MQTT then shows Open Dimmer as `mcu_firmware` and 2.0.14 as `mcu_version`. The
diagnostics build also reports the datapoints 110..123 every 10 seconds.

**Back to a normal version:** the [button rescue](INSTALL.md#button-rescue) installs the release
the Zigbee firmware carries. A Zigbee firmware update alone does not, because the diagnostics
build takes no updates. `make flash-all` no longer does it either: from 2.2.8 a normal build has
no full image.

## Wiring

1. Plug the transformer into the same socket as the module. Oscilloscope channel 1 on the
   transformer's secondary.
2. The phototransistor: collector through the resistor to +3..5 V, emitter to ground, channel 2
   on the collector. Light from the LED pulls channel 2 low.
3. Trigger on the rising zero crossing of channel 1.

## Reading

- The delay is the time from the zero crossing on channel 1 to the edge on channel 2. Look at
  both directions (the rising and the falling half cycle): the detector is not quite symmetric
  (PA4 high 10.07 ms, low 10.02 ms).
- Subtract the delays of the measuring chain:
  - the transformer's phase shift without a load (usually 0.1..0.3 ms or less; compare two
    transformers if you can);
  - the phototransistor's rise and fall time (about 10..20 µs with 1 kΩ);
  - the MCU's interrupt latency: usually about 1 µs, up to about 8 µs when UART bytes arrive at
    the same moment (the UART interrupt goes first, 3..4 µs at a time), rarely about 10 µs (the
    copy of the diagnostics every 10 s). Repeat the reading a few times and take the smallest.
- Write the result into [stock-firmware-analysis.md](stock-firmware-analysis.md). If the delay
  is large (over about 0.3 ms), the firmware can start the conduction earlier by that much.
