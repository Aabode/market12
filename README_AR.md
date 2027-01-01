# Afghan Bazar — دليل التشغيل والبناء

هذا الدليل يشرح إعداد المشروع وتشغيله على Android. التطبيق يستخدم Flutter/GetX
وSupabase فقط؛ لا توجد خدمات Firebase. لم يُبنَ المشروع أو تُشغّل اختبارات Flutter
في بيئة التطوير الحالية، لذلك نفّذ خطوات التحقق أدناه على جهاز يحتوي على الأدوات
المطلوبة قبل اعتبار النسخة جاهزة.

## المتطلبات

- Flutter SDK يتضمن Dart **3.12.2 أو أحدث** (راجع قيد SDK في `pubspec.yaml`).
- Android Studio مع Android SDK وAndroid Emulator، أو هاتف Android مع USB debugging.
- Java/JDK 17، كما يتطلب إعداد Gradle في المشروع.
- Git و`adb`؛ وSupabase CLI فقط إذا كنت ستطبّق migrations من الطرفية.

تحقق من البيئة بعد التثبيت:

```bash
flutter --version
flutter doctor -v
flutter doctor --android-licenses
java -version
```

عالج عناصر Android التي يعرضها `flutter doctor` قبل البناء. يلزم توفر مساحة
لـFlutter وAndroid SDK وملفات البناء المؤقتة.

## تنزيل المشروع

للحصول على التغييرات الموجودة على فرع التنفيذ الحالي:

```bash
git clone --branch copilot/afghan-bazar-implementation \
  https://github.com/Aabode/market12.git
cd market12
```

إذا كان الفرع قد دُمج لاحقًا، استخدم الفرع الافتراضي بدلًا منه.

## إعداد Supabase

1. أنشئ مشروع Supabase، ثم خذ **Project URL** و**publishable/anon key** من إعدادات المشروع.
2. راجع [دليل Supabase](supabase/README.md) واقرأ تحذيره بشأن migration
   `20270101000500_realtime_authorization.sql` قبل تطبيق migrations. لا تطبّقها
   عشوائيًا على مشروع إنتاج؛ migration المذكورة تعتمد نموذج Postgres Changes
   بالقنوات العامة، وتحتاج قرارًا واختبارًا إذا كان المطلوب قنوات Realtime خاصة.
3. عند تطبيق المخطط، استخدم الملفات في `supabase/migrations/` بترتيب أسمائها.
   migration `20270101000800_advertisement_location_categories.sql` أُضيفت
   مؤخرًا ولم يُتحقق من تطبيقها على مشروع Supabase حي.
4. فعّل Email/Password في Supabase Auth. لا يوجد تحقق SMS تجريبي؛ تفعيل تسجيل
   الهاتف يتطلب مزود SMS حقيقيًا وإعدادًا منفصلًا.
5. الولايات الـ34 موجودة في بيانات المرجع. **لا توجد مدن مزروعة**؛ يجب على
   مسؤول النظام استيراد مدن موثقة والتحقق منها قبل ظهورها للمستخدمين.

لتطبيق migrations عبر Supabase CLI، وبعد مراجعة التحذير الخاص بـmigration
`20270101000500` واتخاذ القرار المناسب:

```bash
supabase login
supabase link --project-ref PROJECT_REF
supabase db push
```

لا تستخدم `supabase db push` قبل مراجعة ترتيب migrations وتحذير Realtime أعلاه.

مرّر بيانات العميل وقت التشغيل أو البناء باستخدام Dart defines. لا تضع
`service_role` أو أي مفتاح سري في التطبيق:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY
```

استبدل القيم ببيانات مشروعك. إذا لم تُضبط بيانات Supabase، فلن تعمل عمليات
الحسابات والإعلانات والمفضلة والمراسلة المتصلة بالخادم.

`SUPABASE_REDIRECT_TO` اختياري لاستعادة كلمة المرور. قبل استخدامه، أضف رابط
التحويل إلى قائمة Supabase Auth المسموحة واضبط Android intent filter المطابق؛
راجع `supabase/README.md`.

## تثبيت الحزم وتشغيل التطبيق

من مجلد المشروع:

```bash
flutter pub get
flutter devices
flutter run \
  --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY
```

اختر محاكي Android أو هاتفًا متصلًا. لتشغيل التطبيق دون الطرفية، افتح المشروع
في Android Studio واختر مجلد المشروع ثم شغّل إعداد Android. تطبيق Android ID:
`com.aabode.afghanbazar`.

## فحص المشروع والاختبارات

```bash
flutter analyze
flutter test
```

هذه الاختبارات لا تستبدل اختبار التكامل مع مشروع Supabase حقيقي. اختبر تسجيل
الدخول، رفع الصور وسياسات Storage، نشر إعلان ومراجعته، البحث، المفضلة، الرسائل
وRealtime على بيئة Supabase اختبارية قبل الإنتاج.

## بناء APK

بعد إعداد Android SDK وSupabase:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY
```

ملف APK المتوقع:

```text
build/app/outputs/flutter-apk/app-release.apk
```

تحقق من وجوده بعد نجاح الأمر:

```bash
test -f build/app/outputs/flutter-apk/app-release.apk \
  && echo "APK built successfully"
```

إعداد Gradle الحالي يوقّع نسخة release بمفتاح debug. هذا مناسب للاختبار الداخلي
فقط، وليس للنشر في Google Play. قبل النشر، أنشئ مفتاح توقيع إنتاج، خزّن بياناته
بأمان خارج المستودع، واضبط إعدادات release دون رفع المفتاح أو كلمات مروره إلى Git.

## تثبيت APK على هاتف Android

فعّل Developer options وUSB debugging، وصِل الهاتف، ثم نفّذ:

```bash
adb devices
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

أو انقل ملف APK إلى الهاتف وافتحه، واسمح بالتثبيت من هذا المصدر عند طلب Android.

## ملاحظات وحل مشكلات شائعة

- **Supabase غير مهيأ:** تأكد من تمرير `SUPABASE_URL` و`SUPABASE_ANON_KEY` في كل
  من `flutter run` و`flutter build`.
- **رفض استعلامات قاعدة البيانات:** تأكد من تطبيق migrations بالترتيب، ومن أن
  RLS وStorage policies موجودة على مشروع Supabase نفسه.
- **قائمة المدن فارغة:** هذا متوقع إلى أن يضيف المسؤول بيانات مدن موثقة ويضعها
  بحالة verified وactive.
- **فشل Android build:** راجع `flutter doctor -v`، ثم ثبّت Android SDK والمنصة
  المطلوبة واقبل التراخيص.
- **مفتاح خدمة:** استخدم publishable/anon key فقط داخل التطبيق. لا تستخدم
  `service_role`.

لا يوجد APK جاهز مرفق بهذا المستودع؛ يجب إنشاؤه محليًا بالأوامر أعلاه. كما أن
وجود واجهة أو migration في الكود لا يعني وحده أن ميزة Supabase اختُبرت فعليًا.
