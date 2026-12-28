# Stress ball firmware

This firmware reads three signals from the first stress ball prototype. It sends the signals to a computer through USB.

| Signal | Sensor | Output name | Unit |
|---|---|---|---|
| Grip | Adafruit LPS28 air pressure sensor | `grip_hpa` | hPa above the pressure at rest |
| Tremor | LSM6DS3 on the board | `accel_g` | g |
| Skin conductance | Grove GSR | `gsr_raw` | ADC count, 0 to 1023 |

The firmware does not use Bluetooth. The firmware does not send data to the app or to Supabase.

## Hardware

- Board: Seeed XIAO nRF52840 Sense.
- Power and data: USB-C cable that can transmit data.

| Module pin | Board pin |
|---|---|
| LPS28 VIN | 3V3 |
| LPS28 GND | GND |
| LPS28 SDA | D4 |
| LPS28 SCL | D5 |
| Grove GSR VCC (red) | 3V3 |
| Grove GSR GND (black) | GND |
| Grove GSR SIG (yellow) | A0 |

Do not connect the white wire of the Grove GSR cable.

## Install the tools

1. Install Visual Studio Code.
2. Install the **PlatformIO IDE** extension.

PlatformIO downloads the board platform and the libraries during the first build. `platformio.ini` gives their names.

## Upload

1. Open the folder `firmware/stressball` in Visual Studio Code.
2. Connect the board to the computer.
3. Do not hold the ball.
4. Click **Upload** in the PlatformIO toolbar. As an alternative, use this command:

   ```bash
   pio run -t upload
   ```

If the upload does not start, push the reset button two times quickly. Then start the upload again.

## Run

1. Click **Serial Monitor** in the PlatformIO toolbar. As an alternative, use this command:

   ```bash
   pio device monitor
   ```

2. Do not hold the ball for the first second. The firmware measures the pressure at rest during this time.
3. Read the lines. There are 100 lines for each second:

   ```
   grip_hpa:0.3,accel_g:1.002,gsr_raw:512
   ```

## Errors

| Message | Cause | Correction |
|---|---|---|
| `error:pressure_sensor_not_found` | The board cannot find the LPS28 at address 0x5C. | Examine the four LPS28 wires. Examine the solder joints. |
| `error:motion_sensor_not_found` | The board has no LSM6DS3. | Make sure that the board name includes "Sense". |

## First hardware check

Do these steps when you use the hardware for the first time. If a step fails, stop and correct the problem before you continue.

1. Disconnect the USB cable. Compare each wire with the table in "Hardware".
2. Connect only the board to the computer. Do the steps in "Upload". Make sure that the command shows `[SUCCESS]`.
3. Open the serial monitor. If the modules are not connected, the correct message is `error:pressure_sensor_not_found`. This message shows that the board and the USB connection operate.
4. Disconnect the USB cable. Connect the LPS28 and the Grove GSR. Connect the USB cable again.
5. Do not hold the ball. Open the serial monitor. Make sure that data lines show and that no `error:` line shows.
6. Do the checks in this table:

   | Action | Correct result |
   |---|---|
   | Do not touch the ball. | `grip_hpa` stays near 0. `accel_g` stays near 1. |
   | Hold the ball tightly, then release it. | `grip_hpa` increases, then goes back to a value near 0. |
   | Shake the board carefully. | `accel_g` changes quickly. |
   | Touch the two GSR electrodes with two fingers, then release them. | `gsr_raw` changes, then goes back. |

7. Let the firmware operate for one minute. Make sure that the lines do not stop.
8. Write the date, the commit, and the result of each check in "Test status".

## Test status

| Check | Result |
|---|---|
| PlatformIO build | Passed on 2026-12-27 |
| Upload to the board | Not done |
| Test on the hardware | Not done |

The build used commit `2959d95` with no changes, PlatformIO Core 6.2.0, and macOS on arm64. A second build after `pio run -t clean` also passed. The build used 7724 bytes of RAM (3.3%) and 56280 bytes of flash (6.9%). The compiler gave no warnings for `src/main.cpp`.

The build used these versions:

| Package | Version |
|---|---|
| `platform-seeedboards` | 1.2.1, commit `8935c2d` |
| `framework-arduinoadafruitnrf52` | 1.10101.0 |
| `toolchain-gccarmnoneeabi` | 1.70201.0 |
| `Adafruit_LPS28` | tag `1.0.2`, commit `07e3b7c` |
| `Seeed_Arduino_LSM6DS3` | 2.0.8, commit `719b33a` |

`platformio.ini` does not set a fixed version for `platform-seeedboards` or `Seeed_Arduino_LSM6DS3`. A subsequent build can use different versions.
