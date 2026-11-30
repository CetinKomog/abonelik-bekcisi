# Abonelik Bekçisi — Faz 1

Bu sürümde olanlar:
- Hazır listeden (27 servis) ya da elle abonelik ekleme
- Aylık / yıllık toplam, yaklaşan ödemeler listesi
- Ödeme günü ve trial bitişi bildirimleri (cihazda, internet gerekmez)
- Veriler sadece telefonda tutulur

## Kurulum

```bash
# 1) Platform klasörlerini (android/, ios/) üret
flutter create --org com.komog --project-name abonelik_bekcisi .

# 2) Paketleri indir
flutter pub get

# 3) Testleri çalıştır
flutter test

# 4) Telefonda / emülatörde çalıştır
flutter run
```

`flutter create .` mevcut `lib/` ve `pubspec.yaml` dosyalarına dokunmaz, sadece eksik klasörleri ekler.

## Android ayarları (bildirimler için şart)

**`android/app/build.gradle`** (ya da `build.gradle.kts`) içinde:

```gradle
android {
    compileSdk 34   // veya daha yeni
    compileOptions {
        coreLibraryDesugaringEnabled true
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
}

dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'
}
```

**`android/app/src/main/AndroidManifest.xml`** içinde, `<manifest>` altına:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

ve `<application>` içine:

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

iOS için ek ayar gerekmez; izin, ilk abonelik eklenince istenir.

## Dosya yapısı

```
lib/
  main.dart                      uygulama girişi, tema, Türkçe locale
  models/subscription.dart       abonelik modeli, aylık maliyet, JSON
  utils/billing_dates.dart       sonraki ödeme tarihi hesabı (31 Ocak → 28 Şubat vb.)
  utils/format.dart              ₺ ve tarih formatları
  data/catalog.dart              hazır servis listesi
  services/storage_service.dart  cihazda kaydetme
  services/notification_service.dart  bildirim planlama
  state/subscription_store.dart  uygulama durumu (provider)
  screens/home_screen.dart       ana ekran: toplam + yaklaşan ödemeler
  screens/add_subscription_screen.dart   servis seçme
  screens/subscription_form_screen.dart  ekleme / düzenleme
  widgets/service_avatar.dart    logo yerine renkli baş harf
test/billing_dates_test.dart     tarih, maliyet, fiyat okuma testleri
```

## Bilinen sınırlar

- Bildirimler her abonelik için sonraki 3 ödemeye kadar planlanır (iOS 64 bildirim sınırı). Uygulama her açıldığında tazelenir.
- Logolar yok, renkli baş harf var. Gerçek logolar için marka izinlerine bakmak gerekir.
- Saat dilimi sabit: Europe/Istanbul, bildirim saati 10:00.

## Sıradaki: Faz 2 (Hafta 3-4)

Kullanıcının kartlarını seçmesi (Bonus, Maximum, World, Axess, CardFinans, Paraf) ve abonelik × kart kampanya eşleştirmesi.
