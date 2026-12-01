# تطبيق القرآن الكريم (Quran App)

تطبيق ويب بسيط لقراءة القرآن الكريم والاستماع إليه.

## المميزات
- قائمة 114 سورة مع بحث بالاسم أو الرقم
- نص عثماني بخط كبير مع تحكم في حجم الخط
- ترجمة إنجليزية اختيارية (Sahih International)
- استماع للسورة كاملة أو لكل آية (الشيخ مشاري العفاسي) مع تشغيل متتابع
- علامات مرجعية ومتابعة القراءة من آخر موضع
- وضع ليلي
- تخزين محلي للسور بعد فتحها

## التشغيل
لا يحتاج بناء. افتح `index.html` في المتصفح، أو شغّل خادم محلي:

```
python3 -m http.server 8000
```

ثم افتح http://localhost:8000

## المصادر
- النص والترجمة: [AlQuran Cloud API](https://alquran.cloud/api)
- الصوت: [Islamic Network CDN](https://islamic.network)

---

A simple static web app to read and listen to the Quran. Data and audio are fetched from the AlQuran Cloud API and Islamic Network CDN. No build step.
