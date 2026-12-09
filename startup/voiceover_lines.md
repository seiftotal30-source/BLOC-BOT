# BLOC-BOT video: voice-over lines to record

**One person reads every line.** Use the same person, phone and room for all of them, so the voice sounds the same throughout.

There is **one file per line**. Name each file by its number, for example `L05.mp4`.

The time in brackets is roughly how long the line can last. If you are a little over or under, that's fine: I fit the pictures to your voice.

## How to record (2 minutes of setup, saves a lot of trouble)
- **Room:** a small quiet room with the door and window shut and the fan off. A room with curtains or clothes in it echoes less than an empty classroom.
- **Phone:** hold it about 20 cm from your mouth, a little to the side so your breath doesn't hit it. Use the same phone and the same room for every line.
- **Silence:** stay silent for 1 second before and after each line. I cut it.
- **Speed:** talk a bit slower than normal, as if explaining to a friend.
- **Mistakes:** if you mess up, just say the whole line again in the same file. I keep the last good take.
- **Video:** it doesn't matter. Your face can be in it or not; only the sound is used.

## Block 1: the team and the problem

| # | Line | ~s |
|---|---|---|
| L01 | This is BLOC-BOT: one robot you reconfigure, instead of rebuilding. | 5 |
| L02 | We're Master 2 students in Embedded Systems Electronics at Setif 1 University, supervised by Doctor Hamani Miloud. We've taken part in two editions of the Algerian Robot Cup. | 12 |
| L03 | At ARC 3 and ARC 4, our team rebuilt its robot from scratch for each task: a new chassis, new sensor mounts, new wiring. Building ate the time that was meant for testing. | 13 |
| L04 | The cheap kits in Algerian shops start at about 3,200 dinars. They're loose parts: no controller, and the robot sends no data back, so you can't see what it's doing. | 13 |
| L05 | Complete educational kits cost 21,500 to 24,000 dinars, and they're closed: hard to change when the task changes. | 9 |
| L06 | Clubs need one robot they can reconfigure for each task. | 4 |

(Your existing clip of the two of you, with your own voice, comes between L01 and L02.)

## Block 2: the prototype

| # | Line | ~s |
|---|---|---|
| L07 | BLOC-BOT comes in three parts: the robot, its own handheld controller, and a printed plate with blocs. | 8 |
| L08 | The base is a 3D-printed plate with a regular hole pattern. Nothing is glued to it for good: every part is screwed into the pattern. | 10 |
| L09 | Sensors sit in printed blocs. A flat bloc holds the inertial sensor, an upright bloc holds the ultrasonic sensor, and a large bloc holds the line sensor. Moving a sensor means moving its bloc, in a few seconds. | 15 |
| L10 | On the robot, an ESP32 drives two gear motors through a DRV8833 driver. Slotted sensors count each wheel's turns, an HC-SR04 measures distance at the front, and an MPU6050 measures tilt. Power comes from two 18650 cells. | 17 |
| L11 | The controller is a second ESP32 with a joystick, four buttons and a screen, on its own battery charged over USB-C. It talks to the robot directly over ESP-NOW: no Wi-Fi network, no phone, no computer. | 15 |
| L12 | And the robot talks back: its wheel speeds, front distance and tilt appear live on the screen. | 7 |

## Block 3: the tests

(Changed 8 Dec: the speed and distance measurements are dropped, so L14 and L15 are now about what we can show.)

| # | Line | ~s |
|---|---|---|
| L13 | We tested each part of the system on the real robot, and here is what we saw. | 5 |
| L14 | Driving: the robot is driven around the room from the controller alone, and its wheel speeds show on the screen as it moves. | 9 |
| L15 | Distance: when an object moves in front of the robot, the distance on the screen follows it, even beyond 60 centimetres. | 9 |
| L16 | Tilt: lifting one side of the robot changes the angle on the controller straight away. | 6 |
| L17 | Safety: if the robot hears nothing from the controller for 300 milliseconds, it stops its motors. We switched the controller off mid-drive, and the robot stopped by itself. | 12 |
| L18 | Printing: two fits were corrected after the first prints. The screw hole went from 6.2 to 6 millimetres, and the glued joints got two tenths of a millimetre of play per side. A full set takes about 95 hours to print, and 2,485 dinars of filament. | 17 |
| L19 | What's not there yet: line following, because the sensor sits too high, so a lower bloc is being printed. We still have to measure the real speed and the distance accuracy. And a battery protection board comes before we sell the first kit. | 16 |
| L20 | BLOC-BOT. Reconfigure, don't rebuild. | 3 |

## Also send, if you can
- **Phone clips, if possible:** the controller switched off while driving, and a bloc being moved to another spot.

Even 5–10 s each is enough, and they can be silent.
