#include <Arduino.h>

#define RX_PIN 16
#define TX_PIN 17

#define LED_PIN 2

byte cmd = 0;

HardwareSerial Serial_Port(2);

void setup()
{
  Serial.begin(115200); // serial monitor

  Serial_Port.begin(9600, SERIAL_8N1, RX_PIN, TX_PIN);
  Serial.println("YS-IRTM UART MODULE INITIALIZED");

  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);

  delay(1000); // 1s for stable
}

void loop()
{
  if (Serial_Port.available() > 0)
  {

    delay(20);
    // RECEIVER
    if (Serial_Port.available() >= 3)
    {
      byte uCodeHigh = Serial_Port.read();
      byte uCodeLow = Serial_Port.read();
      cmd = Serial_Port.read();

      Serial.printf("Module nhận được mã IR: %02X %02X %02X\n", uCodeHigh, uCodeLow, cmd);
      if (cmd == 0x43)
      {
        if (digitalRead(LED_PIN) == LOW)
          digitalWrite(LED_PIN, HIGH);
        else
          digitalWrite(LED_PIN, LOW);
      }
    }
    else
    {
      Serial.println("Lỗi nhiễu hoặc gói tin bị thiếu! Đang dọn dẹp Buffer...");
    }

    // Quan trọng nhất: Dọn sạch (xả bỏ) tất cả các byte rác còn dư trong buffer
    // để chuẩn bị đón gói tin hoàn toàn mới cho lần sau
    while (Serial_Port.available() > 0)
    {
      Serial_Port.read();
    }
  }
}
