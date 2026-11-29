# Настройка чтения шагов

## Android (Health Connect)

1. `android/app/build.gradle`: `minSdk = 28`.
2. Замените `MainActivity` (файл `android/app/src/main/kotlin/app/realmwalker/realm_walker/MainActivity.kt`) на содержимое `MainActivity.kt` из этой папки: для запроса разрешений нужен `FlutterFragmentActivity`.
3. Добавьте в `android/app/src/main/AndroidManifest.xml` фрагменты из `AndroidManifest.snippet.xml`.
4. Для публикации в Google Play заполните декларацию по разрешениям Health Connect и политику конфиденциальности.

## iOS (HealthKit)

1. Xcode: Runner → Signing & Capabilities → `+ Capability` → HealthKit.
2. Добавьте в `ios/Runner/Info.plist` ключ из `Info.plist.snippet.xml`. Если пакет `health` потребует `NSHealthUpdateUsageDescription`, добавьте и его.
3. `ios/Podfile`: `platform :ios, '16.0'`.
4. Для публикации заполните App Privacy и объясните, зачем нужны данные «Здоровья».
