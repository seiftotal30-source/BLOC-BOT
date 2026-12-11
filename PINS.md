# BLOC-BOT pin map

One list for both boards, taken from the code on `main` (2026-10-22). Check a pin here before
wiring anything new, and update this file in the same commit when a pin changes.

- **In code**: used by the firmware on `main`.
- **Planned**: in `electronics/README.md` or tested on the bench, not in the robot firmware yet.

## Bloc-Con: controller (ESP32 DevKit V1, `Bloc-Con/src/main.cpp`)

Board labels: D21 = GPIO 21, VP = GPIO 36, VN = GPIO 39.

The board is a 30-pin DevKit V1 with USB-C and a CP2102, read off the board in
`tools and components irl/components/controller_esp32_board.jpg`. Pin rows, from the antenna end
to the USB end:

- One edge: EN, VP, VN, 34, 35, 32, 33, 25, 26, 27, 14, 12, 13, GND, VIN. In the case this
  edge faces the OLED and the right-hand buttons.
- Other edge: 23, 22, TX0, RX0, 21, 19, 18, 5, TX2, RX2, 4, 2, 15, GND, 3V3. In the case this
  edge faces the joystick.

| GPIO | Use | Status | Notes |
|---|---|---|---|
| 25 / 26 | OLED SDA / SCL | in code | I2C (`OLED_SDA` / `OLED_SCL`), moved from 21 / 22 so the OLED wires stay on the OLED's side of the board; 1.3" SH1106 now; 0.96" SSD1306 / 2.42" SSD1309 also supported (`OLED_TYPE` in `Bloc-Con/include/config.h`). A Con with the OLED still on 21 / 22 builds with `pio run -e con_oled_21_22` |
| 5 | HC-SR04 TRIG | in code | strapping pin, fine as an output |
| 18 | HC-SR04 ECHO | in code | through a 1 kΩ / 2 kΩ divider (ECHO is 5 V); HC-SR04 VCC on VIN (5 V) |
| 34 / 35 | joystick X / Y | in code | ADC1, input-only |
| 12 | button UP | in code | **boot risk**: GPIO 12 high at reset stops the ESP32 from booting. Button to GND, no external pull-up; move it if Con ever fails to start |
| 13 | button DOWN | in code | to GND, `INPUT_PULLUP` |
| 14 | button FORWARD | in code | to GND, `INPUT_PULLUP` |
| 27 | button BACK | in code | to GND, `INPUT_PULLUP` |
| 25 / 26 | MPU6050 fallback (bench test) | in code | same I2C bus as the OLED; only used when no data comes from Bloc; the MPU now lives on Bloc GPIO 8 / 9 |

Free: 4, 16, 17, 19, 21, 22, 23, 32, 33, 36 (VP), 39 (VN). Suggested: 36 for battery sense
(input-only ADC1), 32 for the joystick button.

Avoid: 0, 2, 15 (strapping), 6–11 (flash), 1 / 3 (USB serial). With ESP-NOW on, analog
reads only work on ADC1: 32–39.

## Bloc: TEMPORARY stand-in board (ESP-32S / ESP-WROOM-32 DevKit, `include/pins_esp32.h`)

The S3 got fried (2026-12), so a classic ESP32 runs the robot until a new S3 is in. The S3 map
below is unchanged. `platformio.ini` builds the classic ESP32 by default (`default_envs = esp32`);
**set it back to `esp32s3`** when the new S3 goes in. `pio run -e esp32s3` still builds the S3.

The board in use is a 38-pin ESP-32S, labels read off its underside (P13 = GPIO 13, SVP = GPIO 36,
SVN = GPIO 39; the label read as "P24" is GPIO 34, there is no GPIO 24). Pins numbered 1-19 from
the USB end:

- Left: 5V, GND, SD3, SD2, P13, GND, P12, P14, P27, P26, P25, P33, P32, P35, P34, SVN, SVP, EN, 3V3
- Right: CLK, SD0, SD1, P15, P2, P0, P4, P16, P17, P5, P18, P19, GND, P21, RX, TX, P22, P23, GND

| GPIO | Use | Notes |
|---|---|---|
| 25 / 26 | DRV8833 AIN1 / AIN2, left motor | forward = pwm on 26 (AIN2), same as on the S3 |
| 16 / 13 | DRV8833 BIN1 / BIN2, right motor | forward = pwm on 16 (BIN1), tested on the bench. BIN1 was on 27, which never drove the bridge (bad pin or wire); keep 27 unused |
| 18 / 19 | LM393 encoders left / right | 3.3 V, D0 to the pin |
| 21 / 22 | I2C SDA / SCL: MPU6050 (0x68) | the ESP32's default I2C pins |
| 23 / 17 | HC-SR04 TRIG / ECHO (**one sensor only**) | ECHO -> 1k -> 17, 17 -> 2k -> GND; VCC on 5V. Sent to Con as the R distance; L shows no reading |
| 39, 34, 35, 32, 33 | 5-channel line sensor bar, left to right | ADC1, input-only, side by side on the board edge; bar on 3V3 |
| 2 | onboard blue LED: on while Con is connected | replaces the S3's RGB LED |

Wire colours on this build: HC-SR04 ECHO is **green** (to P17 through the 1k, 2k to GND) and
MPU6050 SDA is also **green** (to P21, no resistor). Don't swap them.

Free: 4, 5, 14, 36 (VP, battery sense later through the 100k / 33k divider). Avoid: 0, 2, 12,
15 (strapping), 6–11 (flash), 1 / 3 (USB serial). 5 and 14 glitch at boot, so they don't drive the
motors. With ESP-NOW on, analog reads only work on ADC1: 32–39.

## Bloc: robot (ESP32-S3-DevKitC-1 N16R8, `src/` + `include/pins_esp32s3.h`)

| GPIO | Use | Status | Notes |
|---|---|---|---|
| 13 / 16 | DRV8833 AIN1 / AIN2, left motor | in code | 13 replaced 15, which kept failing on forward. Forward is pwm on 16 (`MOTOR_LEFT_IN1` = 16), so a + speed turns the wheel forward |
| 18 / 17 | DRV8833 BIN1 / BIN2, right motor | in code | forward is pwm on 17 (`MOTOR_RIGHT_IN1` = 17) |
| 40 / 41 | LM393 encoders left / right | in code | sensors on 3.3 V, D0 to the pin, A0 unused |
| 48 | onboard RGB LED: green while Con is connected | in code | `RGB_BUILTIN` in the Arduino core (some DevKitC v1.1 boards wire it to 38) |
| 8 / 9 | I2C SDA / SCL: MPU6050 (0x68) | in code | data sent to Con at 20 Hz; later also the OLED face and TCS34725 |
| 1 | battery sense | planned | ADC1, through the 100k / 33k divider |
| 2, 4, 5, 6, 7 | 5-channel line sensor bar (analog) | in code | left to right; bar on 3V3 so the outputs stay 3.3 V; ADC1; raw values sent to Con at 20 Hz |
| 11 / 12 | HC-SR04 TRIG / ECHO, front right | in code | ECHO -> 1k -> 12, 12 -> 2k -> GND; VCC on 5V |
| 39 / 10 | HC-SR04 TRIG / ECHO, front left | in code | ECHO -> 1k -> 10, 10 -> 2k -> GND; VCC on 5V. The two sensors take turns, one ping every 50 ms, so neither hears the other; both distances sent to Con at 10 Hz |
| 21 | WS2812 data | planned | |
| 47 | passive buzzer | planned | |

DRV8833 STBY (nSLEEP) goes straight to 3.3 V and nFAULT is not connected, so the 13 / 14
entries for them in `electronics/README.md` no longer apply (13 is now AIN1).

Free after everything planned: 42, and 38 (if the RGB LED is on 48); 45 / 46 only with
care. The Flying Fish IR sensor still needs one of these.

Avoid: 0, 3, 45, 46 (strapping), 19 / 20 (native USB), 43 / 44 (UART0), 35–37 (octal PSRAM on
N16R8), 26–32 (flash). With ESP-NOW on, analog reads only work on ADC1: GPIO 1–10.

## Open conflicts

1. **GPIO 13**: AIN1 in code; `electronics/README.md` still lists nFAULT there. Drop nFAULT
   or move it to a free pin.

(The external test LED on GPIO 4, used only to check the ESP-NOW link, was removed from the code
on 2026-10-22, so GPIO 4 is free for the line sensor.)
