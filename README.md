# ExitTo Workout

Minimal Connect IQ app for a Garmin support case. It downloads a FIT workout
from a hardcoded URL and opens it with `System.exitTo(workout.toIntent())`.

- Code: `source/ExitToApp.mc`
- Workout: `workout.fit` (running, 2 steps of 60 seconds), served from this repository
- Device: fēnix 8 47 mm. SDK: 9.3.1

## Run

    monkeyc -f monkey.jungle -d fenix847mm -y /path/to/developer_key -o bin/ExitToWorkout.prg

Copy `bin/ExitToWorkout.prg` to `GARMIN/APPS` on the watch, open the app and press START.
