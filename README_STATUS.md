# سجل العمل وحالة المشروع

> **تاريخ إعداد هذا الملف:** 2027-01-01
>
> **الفرع:** `copilot/afghan-bazar-implementation`
>
> **حالة التغييرات:** غير مُثبتة في commit حتى الآن.
>
> هذا الملف سجل حالة، وليس شهادة اكتمال المشروع. الإضافات الأحدث على Flutter وmigration 008 لم تُختبر بعد.

## 1. ملخص الحالة

### تم تنفيذه في الكود

- إعادة هيكلة كبيرة لطبقة Flutter/Dart وواجهات Marketplace وAuth والملف الشخصي والمواقع واللغة والسمة.
- إضافة backend Supabase/PostgreSQL عبر تسع migrations، مع RLS وStorage وRealtime وSecurity وPrivacy وAdmin/Moderation.
- إضافة وحدة إدارة المدراء في الـ backend فقط؛ **لم تُطلب واجهة Flutter Admin**.
- إضافة اختبارات Dart/Widget جديدة أو معدلة، لكنها **لم تُشغّل** لأن Flutter/Dart SDK غير متاح هنا.

### تم التحقق منه فعليًا

- تنفيذ جميع migrations الثمانية بنجاح في PGlite.
- نجاح اختبارات مؤقتة لـ Admin/Moderation وSecurity/Privacy وMessaging وReplica Identity.
- تدقيق محلي بسيط للـ imports و`git diff --check`.

### ما زال معلقًا

- `flutter pub get`، و`flutter analyze`، و`flutter test`، وإصلاح أخطاء/تحذيرات Compilation.
- اختبارات Flutter والـ emulator وSupabase الحقيقية لكل وظائف التطبيق.
- تطبيق migrations على مشروع Supabase حقيقي واختبار Auth/Storage/Realtime هناك.
- إكمال Requirement 9 للتخزين المؤقت والتحقق من اختباره.
- تحديث `pubspec.lock` بعد توافر Flutter.

### 2.10 تحسينات بعد التدقيق

- أضيفت migration `20270101000800` لحقول موقع الإعلان والحالة، فهارس البحث، وتصنيفات أولية مترجمة؛ لا تتم إضافة مدن غير موثقة.
- أضيفت شاشة نشر إعلان بحالة `pending` مع فئة وولاية ومدينة موثقة، ضغط صور حتى خمس صور، وإعادة ترتيبها.
- رُبطت شاشة الفئات بالبيانات النشطة في Supabase، وأضيفت فلاتر السعر والموقع والحالة وتاريخ النشر والترتيب. البحث يعيد أسماء المواقع المترجمة ومسار الصورة الأولى، ويطلب التطبيق رابطًا موقّعًا من Storage.
- أضيفت شاشة Splash تتحقق من جلسة Supabase، وضُبط Android application ID إلى `com.aabode.afghanbazar` وأيقونة سوق بألوان أفغانستان.
- هذه الإضافات غير مختبرة بعد، ولا تعني اكتمال وظائف المراسلة/المفضلة أو صلاحية APK للنشر.

---

## 2. ما تم تنفيذه في Flutter/Dart

> هذه الأقسام تصف **الإضافات والتعديلات في الكود**، وليس ادعاءً بأن كل شاشة أو تدفق قد اجتاز اختبارًا على جهاز.

### 2.1 architecture وإعادة التنظيم

تمت إضافة وإعادة هيكلة المجلدات التالية:

- `lib/bindings/` — ربط التبعيات/GetX.
- `lib/controllers/` — controllers للحالة والتحميل والتحديث والاستعلامات.
- `lib/core/` — الأخطاء، حالات Async، البيانات، network status، والتحقق من المدخلات.
- `lib/data/` — repositories ونماذج المرجعيات والتخزين المؤقت العام.
- `lib/models/` — نماذج Advertisement وCategory وLocation وNotification والبحث.
- `lib/modules/` — شاشات Home وMy Ads وNotifications وتفاصيل الإعلان.
- `lib/routes/` — أسماء والمسارات.
- `lib/services/` — Supabase وAuth وImage وRealtime وNetwork وCache وError Handling.
- `lib/theme/` — الألوان والسمة.
- `lib/widgets/` — مكونات واجهة قابلة لإعادة الاستخدام.
- `lib/localization/` — الترجمة وdelegate الخاص بها.

كما بقيت مسارات قديمة مثل `lib/controller/`, `lib/repositories/`, `lib/services/`, `lib/utils/`, و`lib/views/` كطبقة توافق/exports لتقليل كسر الواجهات القديمة.

### 2.2 التطبيق والاتجاهات والحالة

- تعديل `lib/main.dart` لتسجيل الخدمات والتبعيات واستخدام مسارات التطبيق.
- إضافة controllers للحالة والتحديث والاستجابة للـ network وإدارة الطلبات القديمة/المتأخرة.
- تحسين Home وMy Ads وNotifications وشاشات Profile وLocation وAuthentication.
- إعادة استخدام components في Home وCategories وCommercial وFeatured وProperties وServices وCreate Ad.
- تعديل shared widgets مثل الأزرار، الحقول، AppBar، transitions، وEmpty/Error/Auth Required states.
- تعديل تنسيقات وشاشات Create Ad الخاصة بالفئات والمكونات المشتركة.

### 2.3 Auth وSupabase وProfile

تمت إضافة/تعديل:

- `lib/services/auth_service.dart`
- `lib/services/supabase_service.dart`
- `lib/services/secure_supabase_storage.dart`
- `lib/views/screens/authentication/auth_screen.dart`
- `lib/views/screens/profile/profile.dart`
- `lib/views/screens/profile/account_deletion_screen.dart`
- `lib/views/screens/profile/privacy_policy_screen.dart`
- إعدادات `android/app/build.gradle.kts` و`AndroidManifest.xml` و`ios/Runner/Info.plist`.

الكود يتضمن توجّهًا لاستخدام Supabase Auth وPKCE وتخزين آمن للجلسة، مع عدم وضع `service_role` في التطبيق. **تسجيل الدخول والتسجيل والاستعادة وحذف الحساب تحتاج اختبارًا حقيقيًا على Supabase وdevice.**

### 2.4 Marketplace وSearch وFavorites وMessaging

تمت إضافة/تعديل:

- `lib/data/repositories/marketplace_repository.dart`
- `lib/data/repositories/marketplace_repository_typed.dart`
- `lib/models/advertisement.dart`
- `lib/models/advertisement_search_result.dart`
- `lib/models/app_notification.dart`
- `lib/services/realtime_service.dart`
- `lib/services/image_service.dart`
- `lib/data/repositories/location_repository.dart`
- `lib/data/reference/afghanistan_location_data.dart`

الكود يغطي واجهات Search/Filtering/Favorites/Messaging/Notifications والبحث عن المواقع ورفع/إدارة الصور. هذه الواجهات تحتاج اختبارات تكامل حقيقية؛ لا تعتبر مجرد وجود الدالة دليلًا على نجاح التدفق.

### 2.5 اللغة والسمة وRTL

- إضافة `AppLocalization` و`AppLocalizationsDelegate`.
- إضافة `LocaleController` مع locales: `fa` (Dari)، `ps` (Pashto)، `en` (English).
- إضافة منطق `isRtl` للغات `fa` و`ps`.
- إضافة ThemeController وواجهات Language Settings وTheme Settings.

**لم تُختبر واجهات RTL والترجمة الثلاث على الأجهزة بعد.**

### 2.6 التخزين المؤقت العام — Requirement 9

تمت إضافة/تعديل:

- `lib/data/local/public_marketplace_cache.dart`
- `lib/data/repositories/marketplace_repository_typed.dart`
- `lib/services/public_category_cache.dart`
- `test/public_cache_sanitization_test.dart`

الكود الحالي يتضمن:

- namespace عام محدد `public_marketplace:`.
- منع قراءة/حذف مفاتيح خارج namespace البحث العام.
- `removeSearch` مع حماية للمفاتيح وإزالة النسخة في الذاكرة.
- hash للنص الخام في مفتاح البحث بدل حفظه مباشرة.
- allowlist لتنظيف الإدخالات القديمة وإزالة روابط signed URLs والملاحظات/الحقول الخاصة قبل الحفظ.
- اختبار `public_cache_sanitization_test.dart` مكتوب.

**لكن Requirement 9 غير مكتمل التحقق حتى تشغيل اختبارات Flutter ومراجعة TTL وinvalidation والسلوك offline وعدم وجود بيانات خاصة في التخزين.**

### 2.7 Validation وError Handling

تمت إضافة/تعديل:

- `lib/core/validation/user_input_validator.dart`
- `lib/core/error/app_error.dart`
- `lib/services/app_error_handler.dart`

يشمل ذلك UUID/text bounds وclosed report reasons ورسائل خطأ آمنة لا تعيد Payloads الخاصة كما هي. تحتاج اختبارات Flutter لتأكيد السلوك.

### 2.8 اختبارات Dart/Widget المضافة أو المعدلة

هذه الملفات موجودة في المستودع، **ولكنها لم تُنفذ**:

- `test/architecture_models_test.dart`
- `test/offline_network_test.dart`
- `test/public_cache_sanitization_test.dart`
- `test/security_privacy_test.dart`
- `test/widget_test.dart` — معدّل.

### 2.9 إعدادات المشروع والوثائق

- تعديل `pubspec.yaml` لإضافة/ضبط dependencies مثل Supabase وsecure storage وimage compression وlocalization.
- تعديل `.gitignore` لاستبعاد artifacts مناسبة.
- تعديل إعدادات Android/iOS المذكورة أعلاه.
- تحديث `README.md` الأصلي بوصف البنية وإعداد التشغيل، مع بقاء `README_STATUS.md` لسجل الحالة التفصيلي.

---

## 3. ما تم تنفيذه في Supabase/PostgreSQL

### 3.1 migrations

| File | المحتوى الرئيسي |
|---|---|
| `20270101000000_create_afghanistan_locations.sql` | Provinces/Cities/User Locations، 34 province seed، RLS، وإزالة سياسات Admin القديمة المعتمدة على JWT. |
| `20270101000100_create_marketplace_schema.sql` | Profiles، Categories، Advertisements، Images، Favorites، Conversations، Messages، Reports، Notifications، Constraints وIndexes وTriggers. |
| `20270101000200_auth_rls_messaging.sql` | RLS وMessaging RPCs وNotification triggers و minimal database admin allowlist و`is_admin()` الآمن. |
| `20270101000300_private_storage.sql` | Private buckets، التحقق من مسارات الصور، وسياسات Owner/Approved/Admin لاحقًا. |
| `20270101000400_search_realtime.sql` | Search RPC، Pagination، Indexes، Realtime publication وReplica Identity. |
| `20270101000500_realtime_authorization.sql` | نسخة مؤقتة لـ Realtime authorization؛ لها تحذير صريح بشأن public envelope. |
| `20270101000600_security_privacy.sql` | moderation/report/conversation/message guards، Privacy hardening، وحذف الحساب ذاتي الخدمة. |
| `20270101000700_admin_moderation.sql` | Admin allowlist كامل، Account Moderations، Admin RLS/RPCs، Disabled Ads، Reports بهدفين، وSuspension guards. |
| `20270101000800_advertisement_location_categories.sql` | حقول مواقع الإعلانات والحالة، فهارس بحث، وفئات ابتدائية مترجمة. |

### 3.2 Admin/Moderation backend

تمت تغطية المتطلبات التالية في الـ backend:

- مراجعة الإعلانات المعلقة والصور وبيانات Profiles المرتبطة بها.
- الموافقة/الرفض/التعطيل للإعلانات عبر `moderate_advertisement`.
- إدارة Categories وProvinces وCities وUser Locations عبر سياسات RLS الخاصة بـ Admin.
- مراجعة Reports عبر `review_report`.
- إدارة الحسابات المبلغ عنها عبر `moderate_reported_account`.
- Suspension يعطّل إعلانات المستخدم ويحاول إبطال Sessions/Refresh Tokens و`banned_until` عندما يتوفر العمود.
- `disabled` مخفي عن Catalog العام، و`disabled_at` محمي، وإعلانات غير approved لا تبقى featured عبر RPC moderation.
- Reactivation لا يعيد نشر الإعلانات تلقائيًا.

### 3.3 الأمان والـ Roles

- `admin_users` في PostgreSQL هو المصدر الوحيد لدور Admin.
- `is_admin()` Security Definer مع `search_path = ''`.
- لا يعتمد Admin على `app_metadata.role` أو Flutter state.
- لم تُنشأ policies قراءة/كتابة للعملاء على `admin_users`، وامتيازات `authenticated` عليه ملغاة.
- لا يوجد default administrator؛ التعيين يتم عبر SQL/dashboard موثوق.
- التنظيف الديناميكي يزيل policies Admin القديمة التي تعتمد مباشرة على `auth.jwt()`/`request.jwt`.
- Reports تدعم هدفًا واحدًا فقط: advertisement أو `reported_user_id`.
- Suspension يتطلب تقرير حساب open/reviewed، ويمنع self-moderation وحماية حسابات المدراء.

**لا توجد واجهة Flutter Admin في هذا النطاق، لأنها لم تُطلب.**

---

## 4. التحقق الذي تم فعليًا

### 4.1 PGlite/PostgreSQL

تم تشغيل Harnesses مؤقتة تحت `/tmp/market12-pglite`، ونتائجها:

- `check.cjs`: نجحت migrations الثمانية السابقة في PGlite؛ migration 008 لم تُختبر بعد. بيانات المدن لا تزال فارغة عمدًا.
- `admin_moderation.cjs`: **FAILURES 0**، وتغطية DB Admin، forged JWT denial، Ad moderation، Categories/Locations، Reports، Account suspension/reactivation، وwrite guards.
- `security.cjs`، `privacy.cjs`، `privacy_extra.cjs`، `privacy_extra2.cjs`، `missing_subject_clean.cjs`، `session_cleanup.cjs`: **FAILURES 0** بعد تصحيح fixtures لاستخدام DB Admin وفصل المستخدمين السلبيين.
- `behavior.cjs` و`replica_identity.cjs`: exit 0.
- `catalog.cjs`: لا Admin policies على allowlist، ولا authenticated grants عليه، و`is_admin` Security Definer، وreport target check موجود.
- `legacy_upgrade.cjs`: `LEGACY_LEFTOVERS []`.
- `idempotent.cjs`: إعادة تطبيق Migration 700 نجحت.

> PGlite يحاكي PostgreSQL فقط. لا يحاكي Supabase Auth، Storage، أو Realtime WebSocket delivery، لذلك نتائجها لا تثبت تشغيل هذه الخدمات الحيّة.

### 4.2 فحص ثابت

- تدقيق imports محلي: **148 Dart files، 0 missing local imports**.
- `git diff --check`: نجح.
- فحص trailing whitespace في `supabase/`: **0**.
- فحص نصي أولي لـ Firebase لم يجد مراجع كود/إعدادات خارج التوثيق؛ هذا **فحص static أولي فقط**، وليس بديلًا عن فحص dependencies وnative configuration النهائي.

---

## 5. ما تبقى — checklist كامل

### 5.1 Flutter/Dart والـ Compilation

- [ ] تثبيت Flutter/Dart SDK في بيئة مناسبة.
- [ ] تشغيل `flutter pub get`.
- [ ] تحديث `pubspec.lock`؛ حاليًا يفتقد entries لـ `supabase_flutter` و`flutter_secure_storage` و`flutter_image_compress`.
- [ ] تشغيل `flutter analyze`.
- [ ] إصلاح أخطاء Compilation.
- [ ] إصلاح التحذيرات المهمة.
- [ ] تشغيل `flutter test` وإصلاح الفشل.

### 5.2 اختبارات الوظائف المطلوبة — Requirement 11

- [ ] Authentication: signup/login/logout/recovery/PKCE/session.
- [ ] Advertisement publishing: draft/pending/approval/rejection وOwner flow.
- [ ] Image uploads: private Storage، signed URLs، replacement/delete.
- [ ] Search and filtering: query/category/price/owner/pagination/cache.
- [ ] Favorites: add/remove/RLS.
- [ ] Messaging: conversations/messages/notifications/Realtime.
- [ ] RLS permissions: positive and negative tests، forged claims، owner/participant boundaries.
- [ ] RTL layouts.
- [ ] Dari، Pashto، English.
- [ ] Android على أحجام شاشات مختلفة/emulator/device.
- [ ] فحص نهائي لعدم بقاء Firebase dependency/configuration.

### 5.3 Supabase الحيّ

- [ ] تطبيق migrations التسع على مشروع Supabase المستهدف.
- [ ] تعيين أول administrator عبر عملية SQL موثوقة فقط.
- [ ] اختبار Admin RPCs وRLS على المشروع الحيّ.
- [ ] اختبار Auth ban/session/token revocation عند Suspension.
- [ ] اختبار Storage cascade وsigned URLs وحذف الحساب.
- [ ] اختبار Realtime WebSocket وRLS؛ Migration 500 مؤقت ولا يجب تطبيقه دون تعديل لمخطط private channels.

### 5.4 Requirement 9 — Cache

- [ ] تشغيل `test/public_cache_sanitization_test.dart`.
- [ ] تشغيل `test/offline_network_test.dart`.
- [ ] مراجعة TTL وexpiry وinvalidation وlegacy rewrite.
- [ ] التأكد من عدم حفظ profiles/messages/reports/credentials أو signed URLs في cache العام.

### 5.5 الاختبارات الإضافية

- [ ] إضافة/تشغيل unit and widget tests للوظائف المهمة التي لم تُغطَّ بعد.
- [ ] عدم اعتبار وجود ملف test دليلًا على نجاحه قبل تشغيله.

---

## 6. أوامر المتابعة في بيئة Flutter

```bash
flutter pub get
flutter analyze
flutter test
```

لتشغيل ملفات محددة:

```bash
flutter test test/public_cache_sanitization_test.dart
flutter test test/offline_network_test.dart
flutter test test/security_privacy_test.dart
flutter test test/architecture_models_test.dart
```

تفاصيل migrations وإعداد Supabase موجودة في [`supabase/README.md`](supabase/README.md).

---

## 7. ملاحظات مهمة ونطاق غير مطلوب

- لا يوجد administrator Flutter UI لأن الطلب كان backend فقط.
- لم تُبذر المدن؛ يجب أن يستورد المدير بيانات verified.
- migration 008 تضيف persistence/filtering لمواقع الإعلانات، لكنها لم تُطبّق أو تُختبر على Supabase حيّ بعد.
- Private Realtime channels غير مكتملة؛ Migration 500 provisional.
- لا توجد live Supabase verification بعد، ولا Flutter analyzer/tests بعد.
- لا تعتبر هذه الملفات دليلًا على أن المشروع جاهز للإطلاق.

---

## 8. أهم ملفات التوثيق

- `README.md` — وصف المشروع الأصلي.
- `README_STATUS.md` — هذا السجل والحالة والمتبقي.
- `supabase/README.md` — إعداد migrations وأمان Supabase وAdmin API.
