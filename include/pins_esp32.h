#ifndef PINS_ESP32_H
#define PINS_ESP32_H

// robot pins, classic esp32 (esp32-s / esp-wroom-32 boards, e.g. nodemcu-32s), see PINS.md
// temporary stand-in for the esp32-s3 (pins_esp32s3.h), which was most likely fried
// do not use 6-11 (flash), 1/3 (usb serial), 0/2/5/12/15 for inputs that can be pulled
// at boot. 34-39 are input-only and have no pull-ups. with esp-now on, analog only on adc1 (32-39)

// drv8833, left motor on bridge a (25 to AIN1, 26 to AIN2)
// IN1 is the pin that gets pwm for forward. the motors are wired so forward is AIN2 / BIN2,
// so IN1 / IN2 are swapped here, as on the s3: a + speed turns the wheels forward
#define MOTOR_LEFT_IN1   26
#define MOTOR_LEFT_IN2   25

// drv8833, right motor on bridge b (27 to BIN1, 13 to BIN2)
// 14 is skipped: it puts out pwm while the esp32 boots, so the motor would twitch
#define MOTOR_RIGHT_IN1  13
#define MOTOR_RIGHT_IN2  27

// lm393 slot sensors, powered from 3.3 V
#define ENCODER_LEFT_PIN   18
#define ENCODER_RIGHT_PIN  19

// i2c: mpu6050 (0x68), later the oled face and tcs34725. the esp32's default i2c pins
#define I2C_SDA_PIN  21
#define I2C_SCL_PIN  22

// front right hc-sr04 on 5 V. echo -> 1k -> gpio 17, gpio 17 -> 2k -> gnd (5 V to 3.3 V)
#define ULTRASONIC_TRIG_PIN  16
#define ULTRASONIC_ECHO_PIN  17

// front left hc-sr04, same wiring: echo -> 1k -> gpio 23, gpio 23 -> 2k -> gnd
#define ULTRASONIC2_TRIG_PIN  4
#define ULTRASONIC2_ECHO_PIN  23

// 5-channel line sensor bar (analog outputs), powered from 3.3 V. adc1 only: wi-fi blocks adc2
// 36 = VP and 39 = VN on the board
#define LINE_PIN_1  36  // far left
#define LINE_PIN_2  39
#define LINE_PIN_3  34  // centre
#define LINE_PIN_4  35
#define LINE_PIN_5  32  // far right

// battery sense (planned): 100k / 33k divider, the last free adc1 pin
#define BATTERY_SENSE_PIN  33

// onboard blue led on gpio 2 (most esp32-s boards): on while con is connected.
// no rgb led on this board
#define LINK_LED_PIN  2

// motor pwm
#define PWM_FREQ         20000  // 20 kHz
#define PWM_RESOLUTION   8      // 0-255

#define PWM_CHANNEL_LEFT_IN1   0
#define PWM_CHANNEL_LEFT_IN2   1
#define PWM_CHANNEL_RIGHT_IN1  2
#define PWM_CHANNEL_RIGHT_IN2  3

#endif
