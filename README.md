# Focus Train Journey (iPhone SwiftUI App)

This repository contains a SwiftUI iPhone app concept where each **task** is a train stop.

## Features implemented

- Enter task names as train stations.
- Start a timed journey where each stop equals **15 minutes**.
- Animated "train window" scene with moving countryside.
- Continuous low-volume ambient carriage chatter simulation.
- At **30 seconds** before the next stop:
  - in-app visual alert,
  - local notification,
  - "ding" sound,
  - spoken audio announcement (text-to-speech) matching the notification.
- At **5 minutes remaining** before the final stop, scenery switches to a London approach visual theme.

## Files

Add these files into an Xcode iOS App project target:

- `TrainJourneyMotivationApp/MotivationJourneyApp.swift`
- `TrainJourneyMotivationApp/ContentView.swift`
- `TrainJourneyMotivationApp/MovingWindowView.swift`
- `TrainJourneyMotivationApp/JourneyManager.swift`
- `TrainJourneyMotivationApp/JourneyStop.swift`

## Run on iPhone (Mac)

1. Open **Xcode 15+**.
2. Create a new project: **App** (iOS, SwiftUI, Swift).
3. Replace generated Swift files with the files above.
4. In the target settings, ensure:
   - iOS deployment target is appropriate for your device,
   - Background Modes are not required for this version.
5. Connect iPhone and select it as run destination.
6. Build and run.
7. Grant notification permissions when prompted.

## Test on Mac before iPhone

- Run in iOS Simulator from Xcode.
- Add 2–3 stops and start journey.
- For quick QA, temporarily reduce `segmentDuration` in `JourneyManager.swift` from `15 * 60` to a smaller value (e.g. `45`) and re-run.

## Notes before App Store submission

- Replace procedural ambience with licensed audio asset(s) if desired.
- Add polished app icon, launch screen assets, privacy strings, and metadata.
- Perform TestFlight testing across device sizes and iOS versions.

