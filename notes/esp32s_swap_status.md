# Status: temporary ESP-32S on Bloc (robot), 2026-12-10

Hand-off note so a later conversation can pick this up. Pins and wiring are in `PINS.md`
("Bloc: TEMPORARY stand-in board").

## What happened

- The robot's ESP32-S3 got fried. A classic **ESP-32S (38-pin, ESP-WROOM-32)** stands in for it
  **temporarily**, until a new S3 arrives.
- Firmware changes (branch `claude/compassionate-heisenberg-mskrie`, not on `main` yet):
  - `include/pins_esp32.h`: new pin map; `include/pins.h` picks it per chip.
  - `platformio.ini`: new `esp32` env (`board = esp32dev`), `default_envs = esp32`.
    **Set it back to `esp32s3` when the new S3 is in.**
  - **One HC-SR04 only** (no left sensor): sent to Con as the R distance, L shows nothing.
  - Link LED: the board's blue LED on GPIO 2 (no RGB LED on this board).
  - Both envs (`esp32`, `esp32s3`) built successfully on 2026-12-10.

## Wiring (done by the user, "wired as the table")

Pins numbered 1-19 from the USB end, as read off the board's underside.

- Left: 5V, GND, SD3, SD2, P13, GND, P12, P14, P27, P26, P25, P33, P32, P35, P34*, SVN, SVP, EN, 3V3
- Right: CLK, SD0, SD1, P15, P2, P0, P4, P16, P17, P5, P18, P19, GND, P21, RX, TX, P22, P23, GND

(*printed "P24" on the board; there is no GPIO 24, it is 34.)

| Part | ESP32 pin |
|---|---|
| DRV8833 AIN1 / AIN2 / BIN1 / BIN2 | P25 / P26 / P27 / P13 |
| Encoders D0 left / right | P18 / P19 (VCC 3V3, A0 empty) |
| MPU6050 VCC, GND, SCL, SDA | 3V3, GND, P22, P21 (XDA, XCL, AD0, INT empty) |
| HC-SR04 TRIG / ECHO | P23 / P17 (ECHO -> 1k -> P17, P17 -> 2k -> GND; VCC on 5V) |
| Line bar, left to right | SVN(39), P34, P35, P32, P33 |
| 470 uF bulk cap | DRV8833 VM (+, long leg) to GND (-, stripe); rated >= 16 V |

Wire colours: HC-SR04 ECHO is green, MPU6050 SDA is also green. All grounds common
(battery -, buck GND, DRV8833 GND, ESP32 GND, sensors).

## Where it stands (open problem)

- ESP32 powered from **USB only** (motors need the battery on VM, so no wheel movement on USB is
  expected).
- User reports: **MPU, acceleration and ultrasonic all show nothing.**
- Most likely cause, not yet confirmed: the user's PC folder is `BLOC-BOT-main`, a copy of `main`,
  which only has the S3 firmware, so the ESP-32S was probably never flashed with the `esp32` build.
- Next steps asked of the user:
  1. Get branch `claude/compassionate-heisenberg-mskrie` (`platformio.ini` must say
     `default_envs = esp32`).
  2. `pio run -t upload` (hold BOOT if stuck on "Connecting..."), then `pio device monitor`,
     press EN.
  3. Paste the serial output. Expected: `=== BLOC-BOT starting ===`, `Motors initialized`,
     `ESP-NOW ready, robot MAC: ...`, `MPU6050 ready`. Also say whether "nothing" was seen in the
     serial monitor or on Con's screen.
- Then: `u` in serial for the ultrasonic, wheels by hand for the encoders, battery on (buck 5V
  unplugged from the ESP32 5V pin while USB is in) and `w` for the motors.
- Offered, not done: merging this branch into `main` (waiting for the user's yes).

## Side notes from the same conversation

- Defence deck: `defence/deck-with-notes/`. The user has no PowerPoint and uses **LibreOffice
  Impress (French UI)**. Slide 14 has two embedded videos; slide 18 is hidden (Q&A jump list).
  The presenter console needs Windows on "Étendre"; the projector wasn't seen as a second screen
  yet ("Écran de présentation" greyed out).
- Remote Control: the user's PC `DESKTOP-3PMNL92` lists `BLOC-BOT-main`, but it isn't offered to
  cloud sessions (`not_available`: maybe the Claude app needs an update, or the folder is under a
  hidden folder). Alternative: a local Claude Code session on the PC.
