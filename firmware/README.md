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

## Test status

The source file compiles with the Seeed nRF52 Arduino core for the Seeed XIAO nRF52840 Sense. No PlatformIO build was done. No test was done on the hardware.
