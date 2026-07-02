#include <Wire.h>
#include "BluetoothSerial.h"

BluetoothSerial SerialBT;

#define BT_NAME "ESP32_FOG"

// Pins
#define SDA_PIN 21
#define SCL_PIN 22
#define BUZZER_PIN 15
#define MOTOR1_PIN 26
#define MOTOR2_PIN 27

// Optional battery ADC. Use voltage divider before connecting battery to GPIO35.
#define BATTERY_ADC_PIN 35
#define USE_BATTERY_ADC false

// MPU6050 registers
#define MPU_ADDR 0x68
#define PWR_MGMT_1 0x6B
#define ACCEL_XOUT_H 0x3B
#define GYRO_XOUT_H 0x43

// PWM for vibration motors only
#define PWM_RESOLUTION 8
#define MOTOR_FREQ 200

String btBuffer = "";

bool liveMode = true;
bool autoAlerts = true;
bool waitingForAck = false;
bool mpuReady = false;

String alertMode = "BOTH"; // VIB / SOUND / BOTH / OFF

unsigned long lastSendTime = 0;
unsigned long alertStartedAt = 0;
unsigned long lastTapTime = 0;

const unsigned long sendInterval = 100; // 10 Hz live data
const unsigned long ackWindowMs = 30000;

int tapCount = 0;

int buzzerLevel = 255; // active buzzer: 0 = off, >0 = on
int motor1Level = 200;
int motor2Level = 200;

float lowThreshold = 0.65;
float highThreshold = 1.45;
const float tapThreshold = 1.75;

// Calibration
float axOffset = 0;
float ayOffset = 0;
float azOffset = 0;

// Filter
float fax = 0;
float fay = 0;
float faz = 1.0;
const float ALPHA = 0.35;

void writeMotorPwm(int pin, int value) {
  value = constrain(value, 0, 255);
  ledcWrite(pin, value);
}

void setBuzzerLevel(int value, bool rememberLevel = true) {
  value = constrain(value, 0, 255);
  if (rememberLevel && value > 0) buzzerLevel = value;

  // Active buzzer on GPIO15: use digitalWrite because PWM made it fail on this hardware.
  if (value > 0) {
    digitalWrite(BUZZER_PIN, HIGH);
  } else {
    digitalWrite(BUZZER_PIN, LOW);
  }
}

void setMotor1Level(int value, bool rememberLevel = true) {
  value = constrain(value, 0, 255);
  if (rememberLevel && value > 0) motor1Level = value;
  writeMotorPwm(MOTOR1_PIN, value);
}

void setMotor2Level(int value, bool rememberLevel = true) {
  value = constrain(value, 0, 255);
  if (rememberLevel && value > 0) motor2Level = value;
  writeMotorPwm(MOTOR2_PIN, value);
}

void allOff() {
  setBuzzerLevel(0, false);
  setMotor1Level(0, false);
  setMotor2Level(0, false);
}

void writeReg(uint8_t reg, uint8_t value) {
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(reg);
  Wire.write(value);
  Wire.endTransmission(true);
}

int16_t readWord(uint8_t reg) {
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(reg);

  byte err = Wire.endTransmission(false);
  if (err != 0) return 0;

  byte n = Wire.requestFrom(MPU_ADDR, 2, true);
  if (n < 2 || Wire.available() < 2) return 0;

  return (Wire.read() << 8) | Wire.read();
}

bool checkMPU() {
  Wire.beginTransmission(MPU_ADDR);
  return Wire.endTransmission() == 0;
}

void readMPU(float &ax, float &ay, float &az, float &gx, float &gy, float &gz) {
  int16_t axRaw = readWord(ACCEL_XOUT_H);
  int16_t ayRaw = readWord(ACCEL_XOUT_H + 2);
  int16_t azRaw = readWord(ACCEL_XOUT_H + 4);

  int16_t gxRaw = readWord(GYRO_XOUT_H);
  int16_t gyRaw = readWord(GYRO_XOUT_H + 2);
  int16_t gzRaw = readWord(GYRO_XOUT_H + 4);

  ax = axRaw / 16384.0;
  ay = ayRaw / 16384.0;
  az = azRaw / 16384.0;

  gx = gxRaw / 131.0;
  gy = gyRaw / 131.0;
  gz = gzRaw / 131.0;
}

void calibrateMPU() {
  if (!mpuReady) return;

  Serial.println("CALIBRATION START");
  SerialBT.println("ACK:CALIBRATION_START");

  float sx = 0;
  float sy = 0;
  float sz = 0;

  for (int i = 0; i < 100; i++) {
    float ax, ay, az, gx, gy, gz;
    readMPU(ax, ay, az, gx, gy, gz);

    sx += ax;
    sy += ay;
    sz += az;

    delay(10);
  }

  axOffset = sx / 100.0;
  ayOffset = sy / 100.0;
  azOffset = (sz / 100.0) - 1.0;

  Serial.println("CALIBRATION DONE");
  SerialBT.println("ACK:CALIBRATION_DONE");
}

void setupMPU() {
  Wire.begin(SDA_PIN, SCL_PIN);
  Wire.setClock(100000);
  delay(300);

  if (!checkMPU()) {
    mpuReady = false;
    Serial.println("MPU:NOT_FOUND");
    SerialBT.println("ERR:MPU_NOT_FOUND");
    return;
  }

  writeReg(PWR_MGMT_1, 0x00);
  delay(300);

  mpuReady = true;
  Serial.println("MPU:FOUND");
  SerialBT.println("ACK:MPU_FOUND");

  calibrateMPU();
}

int batteryPercent() {
  if (!USE_BATTERY_ADC) return -1;

  int raw = analogRead(BATTERY_ADC_PIN);
  int percent = map(raw, 2500, 4095, 0, 100);
  return constrain(percent, 0, 100);
}

void alertOn() {
  if (alertMode == "OFF") {
    allOff();
    return;
  }

  if (alertMode == "SOUND" || alertMode == "BOTH") {
    setBuzzerLevel(buzzerLevel, false);
  } else {
    setBuzzerLevel(0, false);
  }

  if (alertMode == "VIB" || alertMode == "BOTH") {
    setMotor1Level(motor1Level, false);
    setMotor2Level(motor2Level, false);
  } else {
    setMotor1Level(0, false);
    setMotor2Level(0, false);
  }
}

void acknowledgePatient() {
  waitingForAck = false;
  allOff();
  Serial.println("ACK from patient");
  SerialBT.println("ACK:1");
}

void detectFootDoubleTap(float accMag) {
  if (!waitingForAck) return;

  if (accMag > tapThreshold) {
    unsigned long now = millis();

    if (now - lastTapTime < 1200) {
      tapCount++;
    } else {
      tapCount = 1;
    }

    lastTapTime = now;

    if (tapCount >= 2) {
      tapCount = 0;
      acknowledgePatient();
    }
  }
}

void sendLiveData() {
  if (!mpuReady) {
    SerialBT.println("ERR:MPU_NOT_FOUND");
    return;
  }

  float ax, ay, az, gx, gy, gz;
  readMPU(ax, ay, az, gx, gy, gz);

  ax -= axOffset;
  ay -= ayOffset;
  az -= azOffset;

  fax = ALPHA * fax + (1.0 - ALPHA) * ax;
  fay = ALPHA * fay + (1.0 - ALPHA) * ay;
  faz = ALPHA * faz + (1.0 - ALPHA) * az;

  float accMag = sqrt(fax * fax + fay * fay + faz * faz);
  int motionValue = (int)(accMag * 100);

  bool freezingPredicted = (accMag < lowThreshold || accMag > highThreshold);

  // New Flutter format
  SerialBT.print("IMU:");
  SerialBT.print(fax, 4);
  SerialBT.print(",");
  SerialBT.print(fay, 4);
  SerialBT.print(",");
  SerialBT.print(faz, 4);
  SerialBT.print(",");
  SerialBT.print(gx, 4);
  SerialBT.print(",");
  SerialBT.print(gy, 4);
  SerialBT.print(",");
  SerialBT.println(gz, 4);

  // Old compatible format
  SerialBT.print("M:");
  SerialBT.println(motionValue);

  SerialBT.print("FREEZE:");
  SerialBT.println(freezingPredicted ? 1 : 0);

  int bat = batteryPercent();
  if (bat >= 0) {
    SerialBT.print("BAT:");
    SerialBT.println(bat);
  } else {
    SerialBT.println("BAT:NOT_CONNECTED");
  }

  Serial.print("IMU:");
  Serial.print(fax, 4);
  Serial.print(",");
  Serial.print(fay, 4);
  Serial.print(",");
  Serial.print(faz, 4);
  Serial.print(",");
  Serial.print(gx, 4);
  Serial.print(",");
  Serial.print(gy, 4);
  Serial.print(",");
  Serial.println(gz, 4);

  if (freezingPredicted && autoAlerts && !waitingForAck) {
    waitingForAck = true;
    alertStartedAt = millis();
    SerialBT.println("FREEZE:1");
    alertOn();
    delay(250);
    allOff();
  }

  detectFootDoubleTap(accMag);
}

void handleCommand(String cmd) {
  cmd.trim();
  if (cmd.length() == 0) return;

  Serial.print("App command: ");
  Serial.println(cmd);

  if (cmd.startsWith("MODE:")) {
    alertMode = cmd.substring(5);
    SerialBT.println("OK:MODE");
  }

  else if (cmd.startsWith("AUTO:")) {
    autoAlerts = cmd.substring(5).toInt() == 1;
    SerialBT.println("OK:AUTO");
  }

  else if (cmd.startsWith("BZ:")) {
    int value = cmd.substring(3).toInt();
    setBuzzerLevel(value);
    SerialBT.println("OK:BZ");
  }

  else if (cmd.startsWith("M1:")) {
    int value = cmd.substring(3).toInt();
    setMotor1Level(value);
    SerialBT.println("OK:M1");
  }

  else if (cmd.startsWith("M2:")) {
    int value = cmd.substring(3).toInt();
    setMotor2Level(value);
    SerialBT.println("OK:M2");
  }

  else if (cmd.startsWith("ALL:")) {
    int value = cmd.substring(4).toInt();
    setBuzzerLevel(value);
    setMotor1Level(value);
    setMotor2Level(value);
    SerialBT.println("OK:ALL");
  }

  else if (cmd == "TEST") {
    alertOn();
    delay(900);
    allOff();
    SerialBT.println("OK:TEST");
  }

  else if (cmd == "TEST_MOTOR1") {
    setMotor1Level(motor1Level, false);
    delay(700);
    allOff();
    SerialBT.println("ACK:TEST_MOTOR1");
  }

  else if (cmd == "TEST_MOTOR2") {
    setMotor2Level(motor2Level, false);
    delay(700);
    allOff();
    SerialBT.println("ACK:TEST_MOTOR2");
  }

  else if (cmd == "TEST_BUZZER") {
    digitalWrite(BUZZER_PIN, HIGH);
    delay(700);
    digitalWrite(BUZZER_PIN, LOW);
    SerialBT.println("ACK:TEST_BUZZER");
  }

  else if (cmd == "TEST_ALL") {
    alertOn();
    delay(900);
    allOff();
    SerialBT.println("ACK:TEST_ALL");
  }

  else if (cmd == "START_LIVE" || cmd == "START_SESSION") {
    liveMode = true;
    SerialBT.println("ACK:START_LIVE");
  }

  else if (cmd == "STOP_LIVE" || cmd == "STOP_SESSION") {
    liveMode = false;
    allOff();
    SerialBT.println("ACK:STOP_LIVE");
  }

  else if (cmd == "READ_SENSOR" || cmd == "READ_IMU" || cmd == "READ") {
    sendLiveData();
  }

  else if (cmd.startsWith("SET_MOTOR:")) {
    int value = constrain(cmd.substring(10).toInt(), 0, 255);
    motor1Level = value;
    motor2Level = value;
    SerialBT.print("ACK:SET_MOTOR:");
    SerialBT.println(value);
  }

  else if (cmd.startsWith("SET_BUZZER:")) {
    int value = constrain(cmd.substring(11).toInt(), 0, 255);
    buzzerLevel = value;
    SerialBT.print("ACK:SET_BUZZER:");
    SerialBT.println(value);
  }

  else if (cmd == "ALERT_PRE_FOG") {
    setMotor1Level(motor1Level, false);
    delay(700);
    allOff();
    SerialBT.println("ACK:ALERT_PRE_FOG");
  }

  else if (cmd == "ALERT_FOG") {
    alertOn();
    delay(1200);
    allOff();
    SerialBT.println("ACK:ALERT_FOG");
  }

  else if (cmd == "STOP" || cmd == "STOP_ALL") {
    allOff();
    SerialBT.println("OK:STOP");
  }

  else if (cmd == "ACK" || cmd == "OFF") {
    acknowledgePatient();
    SerialBT.println("OK:ACK");
  }

  else if (cmd == "CALIBRATE") {
    calibrateMPU();
  }

  else {
    SerialBT.println("ERR:UNKNOWN_CMD");
  }
}

void readBluetooth() {
  while (SerialBT.available()) {
    char c = SerialBT.read();

    if (c == '\n') {
      handleCommand(btBuffer);
      btBuffer = "";
    } else {
      btBuffer += c;
    }
  }
}

void setup() {
  Serial.begin(115200);
  delay(1000);

  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);

  ledcAttach(MOTOR1_PIN, MOTOR_FREQ, PWM_RESOLUTION);
  ledcAttach(MOTOR2_PIN, MOTOR_FREQ, PWM_RESOLUTION);

  allOff();

  SerialBT.begin(BT_NAME);
  Serial.println("Bluetooth name: ESP32_FOG");

  setupMPU();

  Serial.println("GaitGuard Hardware Ready");

  digitalWrite(BUZZER_PIN, HIGH);
  delay(200);
  digitalWrite(BUZZER_PIN, LOW);
}

void loop() {
  readBluetooth();

  if (liveMode && millis() - lastSendTime >= sendInterval) {
    lastSendTime = millis();
    sendLiveData();
  }

  if (waitingForAck && millis() - alertStartedAt > ackWindowMs) {
    SerialBT.println("NO_ACK:1");
    waitingForAck = false;
    allOff();
  }
}
