#ifndef PINS_ESP32_H
#define PINS_ESP32_H

// TEMPORARY: robot pins on a classic ESP32 (ESP-32S / ESP-WROOM-32 DevKit), used while the
// ESP32-S3 is replaced. the S3 map in pins_esp32s3.h is unchanged; see PINS.md.
// do not use 6-11 (flash), 1/3 (usb serial), 0/2/12/15 (strapping, 2 is only the onboard led).
// 34-39 are input-only with no pull-ups. with esp-now on, analog only works on adc1: 32-39.
// 1/3/5/14/15 twitch at boot, so none of them drives a motor.

// drv8833, left motor on bridge a (25 wired to AIN1, 26 to AIN2)
// IN1 is the pin that gets pwm for forward. the motors are wired so forward is AIN2 / BIN2
// (same as on the S3), so IN1 / IN2 are swapped here: a + speed turns the wheels forward
#define MOTOR_LEFT_IN1   26  // AIN2
#define MOTOR_LEFT_IN2   25  // AIN1

// drv8833, right motor on bridge b (16 wired to BIN1, 13 to BIN2). on this build the right
// motor turns forward with pwm on BIN1 (tested on the bench), unlike the s3 build.
// BIN1 was on 27, which never drove the bridge (bad pin or wire), so it moved to 16
#define MOTOR_RIGHT_IN1  16  // BIN1
#define MOTOR_RIGHT_IN2  13  // BIN2

// lm393 slot sensors, powered from 3.3 V
#define ENCODER_LEFT_PIN   18
#define ENCODER_RIGHT_PIN  19

// i2c: mpu6050 (0x68), the esp32's default i2c pins
#define I2C_SDA_PIN  21
#define I2C_SCL_PIN  22

// one hc-sr04 at the front, on 5 V. echo -> 1k -> gpio 17, gpio 17 -> 2k -> gnd (5 V to 3.3 V).
// no second (left) sensor on this board: ULTRASONIC2_* is left undefined, so the code pings
// only this one and sends it to con as the right distance (left = -1)
#define ULTRASONIC_TRIG_PIN  23
#define ULTRASONIC_ECHO_PIN  17

// 5-channel line sensor bar (analog outputs), powered from 3.3 V. adc1 only: wi-fi blocks adc2.
// 39, 34, 35, 32, 33 sit next to each other on the board edge
#define LINE_PIN_1  39  // far left (board label VN)
#define LINE_PIN_2  34
#define LINE_PIN_3  35  // centre
#define LINE_PIN_4  32
#define LINE_PIN_5  33  // far right

// no rgb led on this board: the blue onboard led (gpio 2) shows the link instead
#define LINK_LED_PIN  2

// motor pwm
#define PWM_FREQ         20000  // 20 kHz
#define PWM_RESOLUTION   8      // 0-255

#define PWM_CHANNEL_LEFT_IN1   0
#define PWM_CHANNEL_LEFT_IN2   1
#define PWM_CHANNEL_RIGHT_IN1  2
#define PWM_CHANNEL_RIGHT_IN2  3

#endif
