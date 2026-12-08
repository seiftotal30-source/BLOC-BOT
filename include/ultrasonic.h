#ifndef ULTRASONIC_H
#define ULTRASONIC_H

// two hc-sr04 at the front, echo through a 1k/2k divider on each:
// left trig 4 / echo 23, right trig 16 / echo 17 on the esp32 (pins.h)
void initUltrasonic();
void setUltrasonicPrint(bool on);  // bench test: print both distances on serial at 10 Hz
bool ultrasonicPrinting();
void updateUltrasonic();  // every 50 ms: read the last ping, fire the other sensor; both sent to con at 10 Hz

#endif
