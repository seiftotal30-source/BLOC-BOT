# BLOC-BOT: incubator video, 6-minute version (draft v2)

This follows the incubator's structure:
- **0–2 min:** the team and the problem.
- **2–4 min:** the prototype and how it works.
- **4–6 min:** the tests and what we learned.

Voices:
- **A** and **B** are the two AI voices of v1 (Andrew and Brian).
- **Seif** is his original clip, with its own sound.

Every number below comes from the thesis or the startup annex. The speed and distance measurements (T1, T3) were dropped on 8 Dec; those tests are shown, not measured.

## Block 1: the team and the problem (0:00–2:00)

| Time | Picture | Voice |
|---|---|---|
| 0:00–0:08 | The robot drives toward the camera; "BLOC-BOT" title | **A:** "This is BLOC-BOT: one robot you reconfigure, instead of rebuilding." |
| 0:08–0:26 | Your clip of the two of you, with names across the bottom | **Seif (original sound)** |
| 0:26–0:40 | Robot photos | **B:** "We're Master 2 students in Embedded Systems Electronics at Setif 1 University, supervised by Dr. Hamani Miloud. We've taken part in two editions of the Algerian Robot Cup." |
| 0:40–1:10 | Animated card 01, "Teams rebuild" | **A:** "At ARC 3 and ARC 4, our team rebuilt its robot from scratch for each task: a new chassis, new sensor mounts, new wiring. Building ate the time that was meant for testing." |
| 1:10–1:35 | Card 02, "Cheap kits" | **B:** "The cheap kits in Algerian shops start at about 3,200 dinars. They're loose parts: no controller, and the robot sends no data back, so you can't see what it's doing." |
| 1:35–1:55 | Card 03, "Educational kits" | **A:** "Complete educational kits cost 21,500 to 24,000 dinars, and they're closed: hard to change when the task changes." |
| 1:55–2:00 | Statement card | **B:** "Clubs need one robot they can reconfigure for each task." |

## Block 2: the prototype (2:00–4:00)

| Time | Picture | Voice |
|---|---|---|
| 2:00–2:15 | Three-part diagram: robot, controller, plate and blocs | **A:** "BLOC-BOT comes in three parts: the robot, its own handheld controller, and a printed plate with blocs." |
| 2:15–2:40 | CAD animation of the plate | **B:** "The base is a 3D-printed plate with a regular hole pattern. Nothing is glued to it for good: every part is screwed into the pattern." |
| 2:40–3:00 | CAD animation of the blocs, then the part photos | **A:** "Sensors sit in printed blocs. A flat bloc holds the inertial sensor, an upright bloc holds the ultrasonic sensor, and a large bloc holds the line sensor. Moving a sensor means moving its bloc, in a few seconds." |
| 3:00–3:25 | Robot photos with labels | **B:** "On the robot, an ESP32 drives two gear motors through a DRV8833 driver. Slotted sensors count each wheel's turns, an HC-SR04 measures distance at the front, and an MPU6050 measures tilt. Power comes from two 18650 cells." |
| 3:25–3:50 | Animated ESP-NOW link, then V1 (controller in the hand) | **A:** "The controller is a second ESP32 with a joystick, four buttons and a screen, on its own cell charged over USB-C. It talks to the robot directly over ESP-NOW: no Wi-Fi network, no phone, no computer." |
| 3:50–4:00 | Zoom on the controller screen | **B:** "And the robot talks back: its wheel speeds, front distance and tilt appear live on the screen." |

## Block 3: the tests (4:00–6:00)

| Time | Picture | Voice |
|---|---|---|
| 4:00–4:10 | Title card, "Tests" | **A:** "We tested each part of the system on the real robot, and here is what we saw." |
| 4:10–4:35 | V2/V3 driving footage, then the zoom on the screen | **B:** "Driving: the robot is driven around the room from the controller alone, and its wheel speeds show on the screen as it moves." |
| 4:35–4:55 | V5 (ultrasonic) | **A:** "Distance: when an object moves in front of the robot, the distance on the screen follows it, even beyond 60 centimetres." |
| 4:55–5:08 | V4 (IMU) | **B:** "Tilt: lifting one side of the robot changes the angle shown on the controller straight away." |
| 5:08–5:22 | Animation of the 300 ms timer, plus a stop clip if we have one | **A:** "Safety: if the robot hears nothing from the controller for 300 milliseconds, it stops its motors. We switched the controller off mid-drive, and the robot stopped by itself." |
| 5:22–5:38 | Part photos with the numbers | **B:** "Printing: two fits were corrected after the first prints. The screw hole went from 6.2 to 6.0 millimetres, and the glued joints got 0.2 millimetres of play per side. A full set takes about 95 hours to print and 2,485 dinars of PETG." |
| 5:38–5:52 | "Lessons" card | **A:** "What's not there yet: line following, because the sensor sits too high, so a lower bloc is being printed. We still have to measure the real speed and the distance accuracy. And a battery protection board comes before we sell the first kit." |
| 5:52–6:00 | End card | **A+B:** "BLOC-BOT. Reconfigure, don't rebuild." |

## Sources
- **Problem figures:** the pitch deck's "problem" slide and the startup annex.
- **Hardware:** thesis Chapters 2 and 3.
- **Fits:** thesis Section T4/T5.
- **Print time and PETG cost:** Table "print-cost" (95 h 08, 2,485 DA).
- **300 ms:** `src/motor.cpp`, `FAILSAFE_TIMEOUT = 300`.
- **Line sensor too high:** the conclusion of thesis Chapter 3.
- **V1 to V5:** `thesis/results/videos`.
