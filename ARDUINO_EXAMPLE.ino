/*
 * مثال على كود Arduino/ESP32 لجهاز القمامة الذكي
 * 
 * المتطلبات:
 * - ESP32 Development Board
 * - Library: ESP32 BLE Arduino (تثبيت من Library Manager)
 * 
 * الوظيفة:
 * - استقبال أوامر من التطبيق عبر Bluetooth
 * - فتح/إغلاق الفتحات الأربعة حسب نوع القمامة
 */

#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// تعريف دبابيس المحركات (غيّرها حسب توصيلاتك)
#define PLASTIC_PIN 2   // دبوس فتحة البلاستيك
#define PAPER_PIN 4     // دبوس فتحة الورق
#define FOOD_PIN 5      // دبوس فتحة الطعام
#define GENERAL_PIN 18  // دبوس فتحة المخلفات العامة

// UUIDs للخدمة والخاصية (يمكنك تغييرها)
// استخدم https://www.uuidgenerator.net/ لإنشاء UUIDs جديدة
#define SERVICE_UUID        "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define CHARACTERISTIC_UUID  "beb5483e-36e1-4688-b7f5-ea07361b26a8"

BLEServer *pServer = NULL;
BLECharacteristic *pCharacteristic = NULL;
bool deviceConnected = false;

// Callback عند الاتصال
class MyServerCallbacks: public BLEServerCallbacks {
    void onConnect(BLEServer* pServer) {
      deviceConnected = true;
      Serial.println("Device Connected");
    }

    void onDisconnect(BLEServer* pServer) {
      deviceConnected = false;
      Serial.println("Device Disconnected");
    }
};

// Callback عند استقبال بيانات
class MyCallbacks: public BLECharacteristicCallbacks {
    void onWrite(BLECharacteristic *pCharacteristic) {
      std::string value = pCharacteristic->getValue();
      
      if (value.length() > 0) {
        Serial.print("Received: ");
        Serial.println(value.c_str());
        
        String command = String(value.c_str());
        command.trim();
        
        // معالجة الأوامر
        if (command.startsWith("OPEN:")) {
          String binType = command.substring(5);
          binType.trim();
          binType.toUpperCase();
          
          Serial.print("Opening bin: ");
          Serial.println(binType);
          
          if (binType == "PLASTIC") {
            openBin(PLASTIC_PIN);
          } else if (binType == "PAPER") {
            openBin(PAPER_PIN);
          } else if (binType == "FOOD") {
            openBin(FOOD_PIN);
          } else if (binType == "GENERAL") {
            openBin(GENERAL_PIN);
          } else {
            Serial.println("Unknown bin type");
          }
        } 
        else if (command == "CLOSE") {
          Serial.println("Closing all bins");
          closeAllBins();
        }
        else {
          Serial.print("Unknown command: ");
          Serial.println(command);
        }
      }
    }
};

void setup() {
  Serial.begin(115200);
  
  // إعداد الدبابيس كمخرجات
  pinMode(PLASTIC_PIN, OUTPUT);
  pinMode(PAPER_PIN, OUTPUT);
  pinMode(FOOD_PIN, OUTPUT);
  pinMode(GENERAL_PIN, OUTPUT);
  
  // إغلاق جميع الفتحات في البداية
  closeAllBins();
  
  // إعداد Bluetooth
  BLEDevice::init("SmartBin-001"); // اسم الجهاز (غيّره حسب الحاجة)
  
  // إنشاء الخادم
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());
  
  // إنشاء الخدمة
  BLEService *pService = pServer->createService(SERVICE_UUID);
  
  // إنشاء الخاصية
  pCharacteristic = pService->createCharacteristic(
    CHARACTERISTIC_UUID,
    BLECharacteristic::PROPERTY_READ   |
    BLECharacteristic::PROPERTY_WRITE  |
    BLECharacteristic::PROPERTY_NOTIFY  |
    BLECharacteristic::PROPERTY_INDICATE
  );
  
  pCharacteristic->setCallbacks(new MyCallbacks());
  
  // إضافة Descriptor
  pCharacteristic->addDescriptor(new BLE2902());
  
  // بدء الخدمة
  pService->start();
  
  // بدء الإعلان
  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(false);
  pAdvertising->setMinPreferred(0x0);
  BLEDevice::startAdvertising();
  
  Serial.println("Smart Bin BLE Server Started");
  Serial.print("Device Name: SmartBin-001");
  Serial.print("\nService UUID: ");
  Serial.println(SERVICE_UUID);
  Serial.print("Characteristic UUID: ");
  Serial.println(CHARACTERISTIC_UUID);
  Serial.println("Waiting for connection...");
}

void loop() {
  // لا حاجة لكود في loop، كل شيء يتم عبر callbacks
  delay(1000);
}

// دالة فتح فتحة محددة
void openBin(int pin) {
  Serial.print("Opening bin on pin ");
  Serial.println(pin);
  
  // فتح الفتحة (HIGH = فتح، LOW = إغلاق)
  // غيّر هذا حسب نوع المحرك المستخدم
  digitalWrite(pin, HIGH);
  delay(2000); // فتح لمدة ثانيتين
  digitalWrite(pin, LOW);
  
  Serial.println("Bin opened and closed");
}

// دالة إغلاق جميع الفتحات
void closeAllBins() {
  digitalWrite(PLASTIC_PIN, LOW);
  digitalWrite(PAPER_PIN, LOW);
  digitalWrite(FOOD_PIN, LOW);
  digitalWrite(GENERAL_PIN, LOW);
  Serial.println("All bins closed");
}

/*
 * ملاحظات:
 * 
 * 1. إذا كنت تستخدم Servo Motors:
 *    - استخدم مكتبة Servo
 *    - غيّر دالة openBin() لاستخدام servo.write()
 * 
 * 2. إذا كنت تستخدم Linear Actuators:
 *    - استخدم PWM للتحكم في الحركة
 *    - غيّر دالة openBin() حسب نوع المشغل
 * 
 * 3. للحصول على عنوان Bluetooth:
 *    - شغّل الكود
 *    - افتح Serial Monitor
 *    - ابحث عن "Device Address" في اللوجات
 *    - أو استخدم تطبيق Bluetooth Scanner
 * 
 * 4. لإنشاء QR Code:
 *    - استخدم العنوان من Serial Monitor
 *    - التنسيق: SMART_BIN:001:SmartBin-001:XX:XX:XX:XX:XX:XX
 *    - استبدل XX:XX:XX:XX:XX:XX بعنوان Bluetooth الفعلي
 */

