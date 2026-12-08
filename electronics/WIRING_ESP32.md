# Bloc wiring on the ESP32-S board

A **temporary stand-in**: since 2026-12-08 the robot runs on a classic **ESP32-S** board
(ESP-WROOM-32 / NodeMCU-32S style), because the S3 was most likely fried and there is no time
to get another. The thesis and the circuit pictures stay on the S3; this file is only for
wiring the stand-in. Everything else stays
the same: DRV8833, TT motors, LM393 encoders, MPU6050, 5-channel line bar, two HC-SR04, 2S pack
and 5 V buck. Only the ESP32 end of each wire moves. Pin list: [`../PINS.md`](../PINS.md);
firmware: `include/pins_esp32.h`, build and upload with `pio run -e esp32 -t upload`.

Pins are named by GPIO number. On the board, VP = GPIO 36 and VN = GPIO 39; some boards print
`D` in front (D25 = GPIO 25). Check your board's silkscreen before plugging anything in.

## Before rewiring: don't fry this one too

1. **Unplug the battery** while moving wires. Never wire with the pack connected.
2. Check the buck output with a multimeter **before** connecting it: it must read 5.0 V.
3. Battery (6.4–8.4 V) goes **only** to the buck input and DRV8833 VM. Never to any ESP32 pin,
   3V3 or 5V.
4. The 5 V from the buck goes to the board's **5V** pin (VIN on some boards). Not 3V3.
5. Don't power the board from USB and the buck at the same time unless the board has a diode
   on 5V. While flashing with USB, unplug the buck's 5 V wire (keep GND).
6. Every sensor's VCC goes to **3V3**, except the two HC-SR04 (5V). Each HC-SR04 ECHO goes
   through its 1k / 2k divider: 5 V straight into a GPIO can kill it.
7. All grounds together: battery −, buck, DRV8833, ESP32, every sensor.
8. First power-up with only the ESP32 connected, then add one part at a time
   (bench commands: `h` on the serial monitor at 115200).

## Power

| From | To |
|---|---|
| Battery + (after the switch) | buck IN+, DRV8833 VM (+ 220–470 µF to GND) |
| Battery − | buck IN−, DRV8833 GND, common GND |
| Buck OUT+ (5.0 V) | ESP32 **5V** (VIN); both HC-SR04 VCC |
| Buck OUT− | ESP32 GND |
| ESP32 **3V3** | DRV8833 STBY / nSLEEP; LM393 VCC ×2; MPU6050 VCC; line bar VCC |

## DRV8833 (motors)

| DRV8833 pin | ESP32 / other |
|---|---|
| AIN1 | GPIO 25 |
| AIN2 | GPIO 26 |
| BIN1 | GPIO 27 |
| BIN2 | GPIO 13 |
| STBY (nSLEEP, SLP) | 3V3 |
| nFAULT | not connected |
| AOUT1 / AOUT2 | left TT motor (same two wires as on the S3) |
| BOUT1 / BOUT2 | right TT motor |
| VM / GND | battery after the switch / common GND |

The motors keep their old wires to the driver, so forward is still AIN2 / BIN2 and a + speed
still drives forward. If a wheel spins backwards on `f`, swap that motor's two wires at the
driver (or swap IN1 / IN2 in `pins_esp32.h`).

## LM393 encoders

| Sensor pin | Left | Right |
|---|---|---|
| VCC | 3V3 | 3V3 |
| GND | GND | GND |
| D0 | GPIO 18 | GPIO 19 |
| A0 | not connected | not connected |

## MPU6050 (I2C)

| MPU6050 | ESP32 |
|---|---|
| VCC | 3V3 |
| GND | GND |
| SDA | GPIO 21 |
| SCL | GPIO 22 |

The OLED face and TCS34725 go on the same two wires later.

## Line sensor bar (5 analog outputs)

| Bar pin | ESP32 |
|---|---|
| VCC | **3V3** (so the outputs never go above 3.3 V) |
| GND | GND |
| OUT1 (far left) | GPIO 36 (VP) |
| OUT2 | GPIO 39 (VN) |
| OUT3 (centre) | GPIO 34 |
| OUT4 | GPIO 35 |
| OUT5 (far right) | GPIO 32 |

These are five of the six ADC1 pins: with ESP-NOW running, ADC2 pins can't read analog.
Re-run the calibration from Con (Start screen): the classic ESP32's ADC reads a bit
differently from the S3's.

## HC-SR04 ×2 (front)

| | Front left | Front right |
|---|---|---|
| VCC | 5V | 5V |
| GND | GND | GND |
| TRIG | GPIO 4 | GPIO 16 |
| ECHO | 1k → GPIO 23, GPIO 23 → 2k → GND | 1k → GPIO 17, GPIO 17 → 2k → GND |

Keep the dividers you already built; only the GPIO end changes.

## Onboard LED

GPIO 2 (the blue LED on most ESP32-S boards) is on while Con is connected. Nothing to wire.
The S3's RGB LED is gone.

## Planned, not in the code yet

| Part | ESP32 | Note |
|---|---|---|
| Battery sense | GPIO 33 | 100k from battery +, 33k to GND, middle to 33 (8.4 V → 2.08 V) |
| WS2812 data | GPIO 5 | may flicker at boot |
| Passive buzzer | GPIO 14 | may click at boot |
| Flying Fish IR D0 | GPIO 15 | VCC on 3V3 |

Left free: GPIO 12 (must stay low at reset, or the ESP32 won't boot) and GPIO 0 (BOOT button).
Never use 6–11 (CMD, CLK, SD0–SD3: the flash chip) or 1 / 3 (TX0 / RX0: USB serial).

## Old → new, for moving wires one at a time

| Part | Old (S3) | New (ESP32) |
|---|---|---|
| DRV8833 AIN1 / AIN2 | 13 / 16 | 25 / 26 |
| DRV8833 BIN1 / BIN2 | 18 / 17 | 27 / 13 |
| Encoders L / R | 40 / 41 | 18 / 19 |
| MPU6050 SDA / SCL | 8 / 9 | 21 / 22 |
| Line bar 1–5 | 2, 4, 5, 6, 7 | 36, 39, 34, 35, 32 |
| HC-SR04 right TRIG / ECHO | 11 / 12 | 16 / 17 |
| HC-SR04 left TRIG / ECHO | 39 / 10 | 4 / 23 |
| Link LED | 48 (RGB) | 2 (onboard) |
| Battery sense (planned) | 1 | 33 |
| WS2812 (planned) | 21 | 5 |
| Buzzer (planned) | 47 | 14 |

## First test after rewiring

1. Upload with only USB connected. The serial monitor shows the MAC and `h` prints the help.
2. Connect the buck (USB unplugged), then Con: the blue LED lights.
3. Add one part at a time and check it with the bench commands: motors, encoders, IMU,
   line bar, then the HC-SR04s.
