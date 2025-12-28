# دليل ربط التطبيق بجهاز القمامة الذكي

## نظرة عامة

التطبيق يتصل بجهاز القمامة عبر خطوتين:
1. **QR Code**: لمعرفة معلومات الجهاز (ID، الاسم، عنوان البلوتوث)
2. **Bluetooth**: للتواصل الفعلي وإرسال الأوامر

---

## متطلبات الجهاز (Hardware)

### 1. مكونات الجهاز المطلوبة:
- **Arduino/ESP32** أو أي متحكم دقيق يدعم Bluetooth
- **مستشعر بلوتوث** (BLE - Bluetooth Low Energy)
- **4 محركات سيرفو** أو **مشغلات خطية** لفتح/إغلاق الفتحات
- **مصدر طاقة** مناسب

### 2. البرمجة المطلوبة للجهاز:

#### أ. إعداد Bluetooth Service:
```cpp
// مثال على ESP32
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// UUID للخدمة (يمكنك تغييره)
#define SERVICE_UUID        "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define CHARACTERISTIC_UUID "beb5483e-36e1-4688-b7f5-ea07361b26a8"

BLEServer *pServer = NULL;
BLECharacteristic *pCharacteristic = NULL;

void setup() {
  BLEDevice::init("SmartBin-001"); // اسم الجهاز
  pServer = BLEDevice::createServer();
  
  BLEService *pService = pServer->createService(SERVICE_UUID);
  pCharacteristic = pService->createCharacteristic(
    CHARACTERISTIC_UUID,
    BLECharacteristic::PROPERTY_READ |
    BLECharacteristic::PROPERTY_WRITE
  );
  
  pService->start();
  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->start();
}
```

#### ب. استقبال الأوامر:
```cpp
void loop() {
  if (pCharacteristic->getValue().length() > 0) {
    String command = pCharacteristic->getValue().c_str();
    
    if (command.startsWith("OPEN:")) {
      String type = command.substring(5);
      
      if (type == "PLASTIC") {
        openBin(1); // فتح فتحة البلاستيك
      } else if (type == "PAPER") {
        openBin(2); // فتح فتحة الورق
      } else if (type == "FOOD") {
        openBin(3); // فتح فتحة الطعام
      } else if (type == "GENERAL") {
        openBin(4); // فتح فتحة المخلفات العامة
      }
    } else if (command == "CLOSE") {
      closeAllBins(); // إغلاق جميع الفتحات
    }
    
    pCharacteristic->setValue("");
  }
}

void openBin(int binNumber) {
  // كود فتح الفتحة المحددة
  // مثال: تشغيل سيرفو أو مشغل خطي
  digitalWrite(binNumber, HIGH);
  delay(2000); // فتح لمدة ثانيتين
  digitalWrite(binNumber, LOW);
}
```

---

## إنشاء QR Code للجهاز

### تنسيق QR Code:
```
SMART_BIN:ID:NAME:BLUETOOTH_ADDRESS
```

### مثال:
```
SMART_BIN:001:Smart Bin 1:AA:BB:CC:DD:EE:FF
```

### خطوات إنشاء QR Code:

#### 1. احصل على عنوان البلوتوث للجهاز:
- من Arduino Serial Monitor
- أو من تطبيق Bluetooth Scanner

#### 2. أنشئ QR Code:
- استخدم أي موقع أو تطبيق لإنشاء QR Code
- أدخل النص بالتنسيق المذكور أعلاه
- اطبع QR Code وضعيه على الجهاز

#### 3. أمثلة على أدوات إنشاء QR Code:
- **موقع**: https://www.qr-code-generator.com/
- **تطبيق**: QR Code Generator (متوفر على App Store/Play Store)

---

## خطوات الربط من التطبيق

### 1. فتح التطبيق:
- شغّل التطبيق على الهاتف

### 2. مسح QR Code:
- اضغط على زر "مسح رمز QR"
- امسح QR Code الموجود على الجهاز
- سيتم استخراج معلومات الجهاز تلقائياً

### 3. الاتصال التلقائي:
- التطبيق سيبحث عن الجهاز عبر Bluetooth
- سيحاول الاتصال تلقائياً
- عند نجاح الاتصال، ستظهر رسالة "متصل"

### 4. استخدام الجهاز:
- اختر نوع القمامة
- ستفتح الفتحة المناسبة
- ارمي القمامة
- اضغط "تم" لإغلاق الفتحة

---

## الأوامر المرسلة من التطبيق

التطبيق يرسل الأوامر التالية للجهاز:

| الأمر | الوصف |
|------|-------|
| `OPEN:PLASTIC` | فتح فتحة البلاستيك |
| `OPEN:PAPER` | فتح فتحة الورق |
| `OPEN:FOOD` | فتح فتحة الطعام |
| `OPEN:GENERAL` | فتح فتحة المخلفات العامة |
| `CLOSE` | إغلاق جميع الفتحات |

---

## استكشاف الأخطاء

### المشكلة: "فشل الاتصال بالجهاز"

**الحلول:**
1. تأكد من تفعيل Bluetooth على الهاتف
2. تأكد من أن الجهاز قيد التشغيل
3. تأكد من أن الجهاز في وضع "قابل للاكتشاف"
4. تأكد من صحة عنوان Bluetooth في QR Code
5. حاول إعادة تشغيل Bluetooth على الهاتف

### المشكلة: "رمز QR غير صحيح"

**الحلول:**
1. تأكد من تنسيق QR Code: `SMART_BIN:ID:NAME:ADDRESS`
2. تأكد من عدم وجود مسافات إضافية
3. أعد إنشاء QR Code

### المشكلة: الجهاز لا يستجيب للأوامر

**الحلول:**
1. تأكد من أن Bluetooth Service يعمل على الجهاز
2. تأكد من أن Characteristic يدعم الكتابة (WRITE)
3. تحقق من Serial Monitor في Arduino لرؤية الأوامر المستلمة
4. تأكد من أن UUIDs متطابقة

---

## تحسينات مقترحة

### 1. إضافة UUIDs محددة:
بدلاً من البحث عن أي Characteristic، استخدم UUIDs محددة:

```dart
// في bluetooth_service.dart
static const String SERVICE_UUID = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
static const String CHARACTERISTIC_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
```

### 2. إضافة إشعارات من الجهاز:
يمكن للجهاز إرسال إشعارات عند فتح/إغلاق الفتحات

### 3. إضافة حالة الاتصال:
عرض حالة الاتصال في الوقت الفعلي

---

## أمثلة على أجهزة متوافقة

- **ESP32**: يدعم BLE بشكل ممتاز
- **Arduino Nano 33 BLE**: يدعم BLE
- **Raspberry Pi**: مع Bluetooth dongle
- **nRF52**: متحكم متخصص في Bluetooth

---

## ملاحظات مهمة

1. **الأمان**: في الإنتاج، أضف تشفير للاتصال
2. **البطارية**: استخدم Bluetooth Low Energy (BLE) لتوفير الطاقة
3. **المدى**: Bluetooth يعمل على مسافة 10-30 متر تقريباً
4. **التوافق**: تأكد من أن الجهاز يدعم BLE 4.0 أو أحدث

---

## الدعم

إذا واجهت أي مشاكل، تحقق من:
- Logs في Serial Monitor للجهاز
- Logs في Flutter Console
- حالة Bluetooth على الهاتف

