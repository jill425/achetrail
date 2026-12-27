#include <Arduino.h>
#include <Adafruit_TinyUSB.h>
#include <Wire.h>
#include <Adafruit_LPS28.h>
#include <LSM6DS3.h>

const uint8_t skinConductancePin = A0;
const uint8_t motionSensorAddress = 0x6A;
const uint32_t sampleIntervalMs = 10;
const uint8_t baselineSampleCount = 50;

Adafruit_LPS28 pressureSensor;
LSM6DS3 motionSensor(I2C_MODE, motionSensorAddress);

float restPressureHpa = 0;
uint32_t nextSampleMs = 0;

void stopWithMessage(const char *message) {
  while (true) {
    Serial.println(message);
    delay(1000);
  }
}

float measureRestPressureHpa() {
  float total = 0;
  for (uint8_t i = 0; i < baselineSampleCount; i++) {
    delay(sampleIntervalMs);
    total += pressureSensor.getPressure();
  }
  return total / baselineSampleCount;
}

void setup() {
  Serial.begin(115200);
  while (!Serial && millis() < 5000) {
    delay(10);
  }

  if (!pressureSensor.begin()) {
    stopWithMessage("error:pressure_sensor_not_found");
  }
  pressureSensor.setFullScaleMode(true);
  pressureSensor.setDataRate(LPS28_ODR_100_HZ);
  pressureSensor.setAveraging(LPS28_AVG_4);

  if (motionSensor.begin() != 0) {
    stopWithMessage("error:motion_sensor_not_found");
  }

  restPressureHpa = measureRestPressureHpa();
  nextSampleMs = millis();
}

void loop() {
  if ((int32_t)(millis() - nextSampleMs) < 0) {
    return;
  }
  nextSampleMs += sampleIntervalMs;

  float gripHpa = pressureSensor.getPressure() - restPressureHpa;
  float x = motionSensor.readFloatAccelX();
  float y = motionSensor.readFloatAccelY();
  float z = motionSensor.readFloatAccelZ();
  float accelerationG = sqrt(x * x + y * y + z * z);
  int skinConductanceRaw = analogRead(skinConductancePin);

  Serial.print("grip_hpa:");
  Serial.print(gripHpa, 1);
  Serial.print(",accel_g:");
  Serial.print(accelerationG, 3);
  Serial.print(",gsr_raw:");
  Serial.println(skinConductanceRaw);
}
