# Trial scope and hardware checks

The primary controller developer confirmed five attempts from E to F on the final newest configuration. All five reached F with autonomous steering and no remote control. The observed completion fraction was 5/5. Individual run identifiers and times for those five attempts were not supplied. No statistical guarantee for future attempts is implied.

## Archived sampling runs

These samples answer a separate question about the connection between route events, sensor results and the classroom floor plan. They include development runs. The full identifiers are in data/derived/classroom_multirun/inputs/index.csv. Times below are UTC+8 in December 2026.

| Run | Successful replies | Positions used | Comments |
|---|---|---|---|
| D14_1431 | 12/12 | 0 | Starting position uncertain |
| D14_1434 | 31/31 | 31 | Partial start and manual stop |
| D14_1453 | 33/34 | 33 | S18 timed out |
| D15_1442 | 50/50 | 48 | Two events lacked distinct positions |
| D15_1448 | 50/50 | 50 | Main maps and turn timing |

In D15_1448 the recorded options include vision mode with infrared input, PWM limit 900, turn command 600 and turn pulses of 300 ms on and 300 ms off. Fifteen entries had recentring evidence. Event 15110 records a search after the last marker. Event 15303 records a stop request. Neither event is a remote steering command. The 75 mm wheelbase in the archived options differs from the 112 mm mechanical drawing. The entry setting used timed approach. Check which dimensions a given control mode uses before any distance-based deployment. Do not use the archived geometry as a physical survey.

## Limits

The vehicle software archives document development states. Only partial-route evidence is available for camera-only steering. V04 records one separate obstacle pass. The field results do not measure the battery energy per run, physical wheel speed at the prescribed simulation setting or the final printed chassis mass. The FEA and motion results are simulation records. The resin production estimates do not include printer electricity.
