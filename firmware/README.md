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

1. Install Arduino IDE 2.
2. Open **Settings**. Add this URL to **Additional boards manager URLs**:
   `https://files.seeedstudio.com/arduino/package_seeeduino_boards_index.json`
3. Open **Boards Manager**. Install **Seeed nRF52 Boards**.
4. Open **Library Manager**. Install **Adafruit LPS28**. Accept the dependencies.
5. Open **Library Manager**. Install **Seeed Arduino LSM6DS3**.

## Upload

1. Open `firmware/stressball/stressball.ino` in Arduino IDE.
2. Connect the board to the computer.
3. Select the board **Seeed XIAO nRF52840 Sense** and its port.
4. Do not hold the ball.
5. Click **Upload**.

If the upload does not start, push the reset button two times quickly. Then select the new port and click **Upload** again.

## Run

1. Open **Serial Monitor**. Set the speed to 115200 baud.
2. Do not hold the ball for the first second. The firmware measures the pressure at rest during this time.
3. Read the lines. There are 100 lines for each second:

   ```
   grip_hpa:0.3,accel_g:1.002,gsr_raw:512
   ```

4. Open **Serial Plotter** to see the signals as curves.

## Errors

| Message | Cause | Correction |
|---|---|---|
| `error:pressure_sensor_not_found` | The board cannot find the LPS28 at address 0x5C. | Examine the four LPS28 wires. Examine the solder joints. |
| `error:motion_sensor_not_found` | The board has no LSM6DS3. | Make sure that the board name includes "Sense". |

## Test status

The firmware compiles for the Seeed XIAO nRF52840 Sense. No test was done on the hardware.
