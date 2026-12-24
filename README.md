# LookAway

A tiny macOS menu bar app that uses the motion sensors in your AirPods to cover your screen when you look away.

## Requirements

- macOS 14 or later
- AirPods with head tracking (AirPods Pro, AirPods Max, AirPods 3 or later)
- Xcode, to build it

## Build

```bash
scripts/build-app.sh
open build/LookAway.app
```

Run the tests with `swift test`.

## Use

1. Put your AirPods in and open LookAway. Allow motion access when macOS asks.
2. Choose **Calibrate** from the menu bar icon and look at the middle of your screen.
3. Look away.

Calibrate again whenever your AirPods reconnect. If the screen is covered while you are looking at it, click it to
recalibrate.

## Limits

- The cover is not a lock. Anyone can click it away, and the keyboard still reaches the app underneath.
- It follows your head, not your eyes.
