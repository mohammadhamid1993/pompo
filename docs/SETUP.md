# الإعداد والنشر

## الفحص

```bash
cd services/api && npm run check && npm test
```

```bash
flutter analyze
```

اختبارات Flutter تُشغل داخل كل حزمة: `flutter test`. وتعمل كلها تلقائياً في GitHub Actions.

## حساب المدير

محلياً:

```bash
cd services/api && npm run admin:local
```

يسأل عن الاسم والرقم وكلمة مرور من 12 حرفاً أو أكثر. الأمر نفسه يستبدل البيانات إذا نسي المدير كلمة مروره، وينهي جلساته. بعد النشر (المرحلة 5) يُستعمل `npm run admin:remote` للقاعدة الحقيقية.

رقم المدير يجب ألا يكون مستعملاً في حساب زبون.

## أيقونة التطبيق

الأصول `design/icon/*.svg` و`*.png` بحجم 1024. بعد تغييرها:

```bash
./design/icon/generate.sh
```

## النصوص

عدّل `packages/l10n/lib/src/arb/app_*.arb` ثم:

```bash
cd packages/l10n && flutter gen-l10n
```

## بناء التطبيقات

```bash
cd apps/customer && flutter build web --release --dart-define=API_URL=https://عنوان-الخدمة
```

- **Android:** معرف التطبيق `com.bombocarwash.app`. نسخة release موقعة حالياً بمفتاح التجربة، ولا تصلح للمتجر قبل إنشاء مفتاح توقيع.
- **iOS:** يحتاج جهاز Mac وXcode وحساب Apple Developer.

## النشر على Cloudflare (المرحلة 5)

لم يُنفذ بعد. `database_id` في `wrangler.jsonc` أصفار حتى تُنشأ القاعدة الحقيقية. المطلوب وقتها: حساب Cloudflare بخطة Workers المدفوعة (السبب في [المعمارية](ARCHITECTURE.md)) مع تفعيل R2، ورمز API بصلاحيات Workers وD1 وR2 وPages فقط.
