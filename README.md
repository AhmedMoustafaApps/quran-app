# تطبيق القرآن الكريم (Flutter)

تطبيق Flutter لقراءة القرآن والاستماع إليه، متجاوب مع الموبايل والتابلت والديسكتوب.

## المميزات
- 114 سورة مع بحث بالاسم أو الرقم
- نص عثماني بخط Amiri Quran مع تحكم في حجم الخط
- ترجمة إنجليزية اختيارية (Sahih International)
- استماع للسورة كاملة أو لكل آية (مشاري العفاسي) مع تشغيل متتابع
- علامات مرجعية ومتابعة القراءة من آخر موضع
- وضع ليلي، وتخزين محلي للسور بعد فتحها

## التجاوب
- أقل من 900 بكسل (موبايل): قائمة السور ثم شاشة القراءة
- 900 بكسل أو أكثر (تابلت/ديسكتوب/ويب): قائمة السور على الجانب والقراءة بجانبها
- عرض النص محدود بـ 820 بكسل والخط يكبر قليلا على الشاشات الكبيرة

## التشغيل
المستودع فيه كود Dart فقط (lib و pubspec). ولّد ملفات المنصات مرة واحدة:

```
flutter create --project-name quran_app --org com.ahmed --platforms android,ios,web .
flutter pub get
flutter run
```

على أندرويد، فعّل الإنترنت في `android/app/src/main/AndroidManifest.xml` لو ظهر خطأ شبكة في نسخة release:
`<uses-permission android:name="android.permission.INTERNET"/>`

## المصادر
- النص والترجمة: [AlQuran Cloud API](https://alquran.cloud/api)
- الصوت: [Islamic Network CDN](https://islamic.network)

ملاحظة: ملفات index.html و app.js و style.css و manifest.json في الجذر هي النسخة الويب القديمة (HTML/JS) وتشتغل بشكل مستقل.

---

A responsive Flutter Quran app (read, listen, bookmark, dark mode). This repo has the Dart source only; run `flutter create .` once to generate platform folders. The old plain-HTML version is still in the repo root.
