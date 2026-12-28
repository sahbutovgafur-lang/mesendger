# Мессенджер, этапы 1–2

1. Создайте проект на supabase.com, выполните supabase/schema.sql в SQL Editor.
2. Authentication → Providers → Phone: включите. Для проверки добавьте два тестовых номера с кодами
   (Test phone numbers). Для настоящих SMS нужен платный провайдер (Twilio и т. п.).
3. Установите Flutter, в этой папке:
   flutter create .
   flutter pub get
   flutter run --dart-define=SUPABASE_URL=https://ВАШ.supabase.co --dart-define=SUPABASE_KEY=ВАШ_ANON_KEY
4. iPhone: в ios/Runner/Info.plist добавьте NSPhotoLibraryUsageDescription. Для сборки нужен Mac с Xcode.
   Android (release): в android/app/src/main/AndroidManifest.xml добавьте разрешение android.permission.INTERNET.

service_role ключ в приложение не вставляйте.

## Этап 2
После schema.sql выполните supabase/stage2.sql. Чтобы создавать кланы, добавьте себя в разработчики:
insert into developers select id from profiles where username = 'ваш_юзернейм';

## Этап 3
Выполните supabase/stage3.sql.

## APK без установки Flutter (только Android)
1. Загрузите содержимое папки (вместе с .github) в новый репозиторий GitHub.
2. Settings → Secrets and variables → Actions: добавьте SUPABASE_URL и SUPABASE_KEY (anon).
3. Вкладка Actions → apk → Run workflow. Готовый APK будет в Artifacts.
