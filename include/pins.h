#ifndef PINS_H
#define PINS_H

// the robot's main board is the esp32-s3. a classic esp32 (esp-32s) stands in for it
// TEMPORARILY: build with `pio run -e esp32` for that one (see PINS.md)
#if defined(CONFIG_IDF_TARGET_ESP32S3)
#include "pins_esp32s3.h"
#elif defined(CONFIG_IDF_TARGET_ESP32)
#include "pins_esp32.h"
#else
#error "BLOC-BOT robot pins are only defined for the ESP32-S3 and the classic ESP32"
#endif

#endif
