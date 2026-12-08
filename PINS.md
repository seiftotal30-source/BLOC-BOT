# BLOC-BOT pin map

One list for both boards, taken from the code (robot board changed on 2026-12-08). Check a pin here before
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

## Bloc: robot (ESP32-S board, classic ESP32, `src/` + `include/pins_esp32.h`)

Temporary stand-in since 2026-12-08: the S3 was most likely fried and there is no time to get
another one. The thesis and the circuit pictures stay on the S3. Build with
`pio run -e esp32` (the default). Step-by-step wiring: [`electronics/WIRING_ESP32.md`](electronics/WIRING_ESP32.md).

GPIO numbers are the same on every ESP32-S / NodeMCU-32S / ESP-WROOM-32 board; only the printed
labels differ (VP = 36, VN = 39).

| GPIO | Use | Status | Notes |
|---|---|---|---|
| 26 / 25 | DRV8833 AIN2 / AIN1, left motor | in code | forward is pwm on 26 (`MOTOR_LEFT_IN1` = 26), as on the S3 (forward on AIN2) |
| 13 / 27 | DRV8833 BIN2 / BIN1, right motor | in code | forward is pwm on 13 (`MOTOR_RIGHT_IN1` = 13). 14 skipped: it puts out pwm during boot |
| 18 / 19 | LM393 encoders left / right | in code | sensors on 3.3 V, D0 to the pin, `INPUT_PULLUP` |
| 2 | onboard blue LED: on while Con is connected | in code | strapping pin, fine as an output; replaces the S3's RGB LED |
| 21 / 22 | I2C SDA / SCL: MPU6050 (0x68) | in code | the ESP32's default I2C pins; later also the OLED face and TCS34725 |
| 36 (VP), 39 (VN), 34, 35, 32 | 5-channel line sensor bar (analog), left to right | in code | ADC1; bar on 3V3 so the outputs stay 3.3 V |
| 33 | battery sense | planned | last free ADC1 pin, through the 100k / 33k divider (8.4 V -> 2.08 V) |
| 16 / 17 | HC-SR04 TRIG / ECHO, front right | in code | ECHO -> 1k -> 17, 17 -> 2k -> GND; VCC on 5V |
| 4 / 23 | HC-SR04 TRIG / ECHO, front left | in code | ECHO -> 1k -> 23, 23 -> 2k -> GND; VCC on 5V |
| 5 | WS2812 data | planned | strapping pin; may flicker the LEDs during boot |
| 14 | passive buzzer | planned | may click during boot (pwm on 14 at reset) |
| 15 | Flying Fish IR sensor (D0) | planned | strapping pin: low at reset only mutes the boot log, so harmless for an input |

Free after everything planned: 12 (only for something that stays low at reset; high at reset
stops the ESP32 from booting) and 0 (BOOT button).

Avoid: 6–11 (flash, the CMD / CLK / SD0–SD3 pins on 38-pin boards), 1 / 3 (USB serial).
34–39 are input-only with no internal pull-ups. With ESP-NOW on, analog reads only work on
ADC1: 32–39, which is why all six ADC1 pins go to the line bar and battery sense.

### Old board: ESP32-S3-DevKitC-1 N16R8 (`include/pins_esp32s3.h`, `pio run -e esp32s3`)

Kept so the S3 still builds if a new one is bought: motors 16 / 13 (L), 17 / 18 (R); encoders
40 / 41; I2C 8 / 9; line bar 2, 4, 5, 6, 7; HC-SR04 right 11 / 12, left 39 / 10; RGB LED 48.

## Open conflicts

None on the ESP32 map. DRV8833 STBY (nSLEEP) goes straight to 3.3 V and nFAULT is not
connected, as on the S3.
