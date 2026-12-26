# LookAway

A tiny macOS menu bar app that uses the motion sensors in your AirPods to cover your screen when you look away, or lock your Mac when you walk away.

## Features

- Covers or dims every display when you turn your head, and reveals them when you look back
- Locks your Mac when you walk off or go out of range
- Can pause Spotify and Apple Music while you look away
- Gives subtle sound and trackpad feedback

## Requirements

- macOS 14 or later, on Apple Silicon or Intel
- AirPods with head tracking (AirPods Pro, AirPods Max, AirPods 3 or later)
- Xcode, to build it

## Build

```bash
scripts/build-app.sh
open build/LookAway.app
```

Builds made this way have an ad hoc signature, so macOS may ask for motion access again after each rebuild.

Run the tests with `swift test`.

## Use

1. Put your AirPods in and open LookAway. Allow motion access when macOS asks.
2. Choose **Calibrate** from the menu bar icon and look at the middle of your screen.
3. Look away.

Calibrate again whenever your AirPods reconnect. If the screen is covered while you are looking at it, click it to
recalibrate.

## Limits

- The cover alone is not a lock. Anyone can click it away, and the keyboard still reaches the app underneath.
- Locking uses a private macOS call, because there is no public one. If it fails, the display is put to sleep instead.
- Taking your AirPods out while facing the screen does not lock or cover it.
- It follows your head, not your eyes.

## License

LookAway is licensed under the [GNU Affero General Public License v3.0](LICENSE).
