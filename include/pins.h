#ifndef PINS_H
#define PINS_H

// classic esp32 (esp32-s board, the robot now) or esp32-s3 (the old board)
#if defined(CONFIG_IDF_TARGET_ESP32S3)
#include "pins_esp32s3.h"
#elif defined(CONFIG_IDF_TARGET_ESP32)
#include "pins_esp32.h"
#else
#error "BLOC-BOT robot pins are only defined for the ESP32 and the ESP32-S3"
#endif

#endif
