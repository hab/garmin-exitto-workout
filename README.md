# Data fields crash during an activity started with System.exitTo

Minimal Connect IQ app for a Garmin support case. It downloads a FIT workout
from a hardcoded URL and opens it with `System.exitTo(workout.toIntent())`.

## Problem

When a running workout is started from a Connect IQ app with `System.exitTo`,
the Connect IQ data fields in the activity crash after 5 to 40 minutes. The
activity itself continues, but the data from those fields is lost.

## Steps to reproduce

1. Add one or more custom Connect IQ data fields to the Run activity, including
   one that records its own data to the FIT file.
2. Connect the watch to a phone with Garmin Connect and internet access.
3. Open **ExitTo Workout** on the watch and press START. The app downloads `workout.fit`.
4. "Launch Workout?" appears. Confirm it.
5. Start the activity and run for at least 45 minutes.

## Expected behaviour

The Connect IQ data fields work for the whole activity and their data is
recorded, as when the activity is started from the watch's own menu.

## Actual behaviour

- The workout opens and the activity starts normally.
- After usually 5 to 40 minutes, the Connect IQ data fields crash and show the "IQ!" icon.
- The activity continues. The watch's own data (heart rate, GPS, pace) is still recorded.
- The data from the Connect IQ data fields is lost. In the FIT files, the
  developer fields repeat their last value, are missing for the rest of the
  activity, or both.

## What we have found

We saw this with our own app, which downloads and starts workouts with the same
calls as this one. We checked the FIT files of about 100 runs from June to
November 2026, all with the same custom data field, which shows and records data
from an external sensor. "Affected" means that its developer fields were frozen
or missing for at least 15 seconds while running.

- 23 of the 23 affected runs used a workout file downloaded like this.
- It happened with three versions of the custom data field and with several
  watch firmware versions.
- Our app has no background service, and only the `Communications` and
  `PersistedContent` permissions.

This is a correlation, not a proven cause. 

## Environment

- Watch: fēnix 8 47 mm
- Watch firmware: seen from 22.38 to 24.2. Current version: 24.2
- Connect IQ SDK: 9.3.1, `minApiLevel` 6.0.0

## Simulator

The simulator does not run the native activity app, so it cannot show the
problem. The download and `System.exitTo` work there: after confirming, it shows
"Intent Launched" with type Workout and name "ExitTo test".

## Files

- `source/ExitToApp.mc`: all the code
- `workout.fit`: running workout. The app downloads it from
  <https://raw.githubusercontent.com/hab/garmin-exitto-workout/main/workout.fit>

## Build and install

    monkeyc -f monkey.jungle -d fenix847mm -y /path/to/developer_key -o bin/ExitToWorkout.prg

Copy `bin/ExitToWorkout.prg` to `GARMIN/APPS` on the watch.
