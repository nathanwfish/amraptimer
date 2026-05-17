# AMRAP Timer

A landscape-only iPhone AMRAP workout timer built with SwiftUI.

## Run

Open `AMRAPTimer.xcodeproj` in Xcode, choose the `AMRAPTimer` scheme, then run on an iPhone simulator or device.

For a physical iPhone, set your Apple developer team in the target's Signing & Capabilities settings and change the bundle identifier from `com.example.AMRAPTimer` if needed.

## Controls

- Timer side: tap to start or pause.
- Timer side: long press to reset the timer.
- Counter side: tap to increment the count.
- Counter side: long press to reset the count.
- Presets: choose common AMRAP durations before the timer is running.
- Stepper: adjust the workout duration from 1 to 99 minutes.

The app disables the idle timer while the workout screen is visible and uses a playback audio session for the end-of-workout buzzer.
