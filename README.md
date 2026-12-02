# تطبيق القرآن الكريم (Flutter)

تطبيق Flutter لقراءة القرآن والاستماع إليه، متجاوب مع الموبايل والتابلت والديسكتوب.

## لقطات من التطبيق

<p align="center">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/desktop-light.jpg" width="48%" alt="ديسكتوب - فاتح">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/desktop-dark.jpg" width="48%" alt="ديسكتوب - ليلي">
</p>
<p align="center">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/mobile-list.jpg" width="24%" alt="موبايل - قائمة السور">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/mobile-reader.jpg" width="24%" alt="موبايل - القراءة">
</p>

**ديمو مباشر:** https://ahmedmoustafaapps.github.io/quran-app/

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

## البنية
المشروع مبني بـ Cubit (حزمة flutter_bloc) وفصل واضح بين الطبقات:

```
lib/
  main.dart
  app.dart
  core/            الثوابت والثيم وأرقام عربية
  data/
    models/        Surah و Ayah و Bookmark
    quran_repository.dart
  cubits/
    settings/      الخط والوضع الليلي والعلامات وآخر موضع
    surahs/        تحميل السور والبحث
    reader/        آيات السورة والترجمة
    audio/         تشغيل السورة أو الآية
    selection/     السورة المحددة
  ui/
    home_page.dart
    surah_list.dart
    reader_view.dart
    widgets/
test/
```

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

---

A responsive Flutter Quran app (read, listen, bookmark, dark mode). This repo has the Dart source only; run `flutter create .` once to generate platform folders.
