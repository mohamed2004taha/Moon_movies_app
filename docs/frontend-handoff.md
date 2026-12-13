# Moon Movies • تقرير تسليم الواجهات

## الشاشات

| الشاشة | الملف داخل lib/screens | المراجعة |
| --- | --- | --- |
| Welcome | welcome_screen.dart | اللوجو والبوسترات وزر Get Started |
| Home | home_screen.dart | فيلم مميز، قائمة أفقية، شبكة، فتح التفاصيل وSee All |
| Movie Details | movie_details_screen.dart | نبذة وتصنيفات وبيانات، مفضلة، حفظ وإزالة وView |
| Search | search_screen.dart | البحث بالعنوان، مسح، تحقق من الإدخال، نتائج فارغة وإعادة المحاولة |
| My Watchlist | watchlist_screen.dart | عدد المحفوظات، إزالة وتراجع، حالة فارغة ورجوع للرئيسية |

مصدر التصميم هو ملفات HTML الخمسة وملف نظام التصميم في [تصدير Stitch](stitch_export/). النصوص بالإنجليزية مثل التصميم. استخدمنا مكونات المشروع الموجودة في lib/widgets وlib/theme. أزرار تبديل حالات العرض في التصدير مخصصة للمعاينة. التطبيق بيعرض الحالات تلقائيًا حسب نتيجة الطلب.

## تجربة سريعة

1. اختاري Get Started ثم View Details. اضغطي على القلب وبعدها Add to Watchlist ثم View.
2. احذفي الفيلم من القائمة وجربي Undo. افتحي الفيلم تاني للتحقق من حالة القلب والحفظ.
3. ابحثي عن Horizon لعرض Orbital Horizon، ثم عن xyz لاختبار الحالة الفارغة. امسحي الحقل واضغطي Search لاختبار التحقق.
4. اختاري See All في الرئيسية. هتظهر أفلام القسم نفسه في تبويب البحث. زر المسح بيرجع الكتالوج بالكامل.

## حدود النسخة

- خمسة أفلام تجريبية. تفاصيل الأفلام غير الواردة في التصميم بيانات توضيحية. البحث بيتحقق من العنوان فعليًا، وبالتالي عدد النتائج قد يختلف عن الصورة الثابتة في التصميم.
- القائمة تبدأ فاضية. الحفظ والمفضلة مستمران أثناء التنقل فقط، وآخر إزالة من القائمة يمكن التراجع عنها أثناء ظهور الإشعار. تحديث الصفحة بيصفّر الحالة.
- روابط صور الأفلام في التصدير تحوّل لصفحة تسجيل دخول Google. استخدمنا صورًا بديلة من Unsplash محفوظة محليًا. اللوجو والشعار من المشروع. الخطوط Manrope وInter وJetBrains Mono مع تراخيصها في assets/fonts.
- لا توجد طلبات لخدمة أفلام خارجية أو مفاتيح API. لم يتم اعتماد عقد أو تنفيذ خادم أو تشغيل فيديو.

## Backend handoff

The UI accepts a MovieRepository through MoonMoviesApp. Replace DemoMovieRepository in lib/services/movie_repository.dart with an adapter after agreeing on the API. The adapter should map responses to lib/models/movie.dart. These are client needs for discussion.

| Flow | Current behavior | Decision for integration |
| --- | --- | --- |
| Discover | discover() returns featured, trending and popular | Decide how to handle missing featured content and pagination for See All |
| Search | search(title) matches trimmed titles ignoring case. Empty input to the repository loads the catalog | Agree on catalog, query parameters, page size and empty results |
| Details | Opening a card uses the full movie object | Decide whether list responses include details or require lookup by stable ID |
| Watchlist | lib/app.dart saves by movie ID, newest first | Decide on user identity, storage, list, add, remove and undo behavior |
| Favorite | Independent set of IDs | Decide whether favorites should sync across devices |

Movie fields currently used include id, title, poster, optional backdrop, rating out of 10, year, runtime, genres, optional summary, overview, release date, language, vote count and status. Dates, runtime and votes are formatted for display. Agree on raw types, null handling and localization before wiring a real service. Images may be bundled asset paths or HTTPS URLs. Check cross-origin access for the web client.

## Verification

Flutter 3.50.2 and Dart 3.14.2 were available locally. Static analysis passed. Three widget tests cover save and undo, narrow-screen search and validation, and discovery and search error recovery. The tests use demo data and simulated failures. Device testing and live API testing remain open.

## Temporary artwork

- [orbital.jpg](https://images.unsplash.com/photo-1446776811953-b23d57bd21aa)
- [harbor.jpg](https://images.unsplash.com/photo-1518837695005-2083093ee35b)
- [crimson.jpg](https://images.unsplash.com/photo-1500530855697-b586d89ba3ee)
- [midnight.jpg](https://images.unsplash.com/photo-1519608487953-e999c86e7455)
- [emerald.jpg](https://images.unsplash.com/photo-1470770841072-f978cf4d019e)
- [backdrop.jpg](https://images.unsplash.com/photo-1451187580459-43490279c0fa)

## تشغيل ومراجعة نسخة الويب

من مجلد المشروع على جهاز عليه Flutter، شغّلي الأوامر التالية بالترتيب.

```sh
flutter pub get
flutter run -d chrome
```

نجح بناء نسخة الويب باستخدام الأمر التالي. ملفات البناء داخل build/web مستبعدة من Git. يمكن إعادة توليدها على جهاز الزميل.

```sh
flutter build web --no-web-resources-cdn
```

اختبارات Flutter المحلية الثلاثة نجحت. محاولتا تشغيل الاختبارات داخل Chrome باستخدام JavaScript وWebAssembly واجهتا أخطاء عند تحميل بيئة الاختبار، قبل تنفيذ الاختبارات. لم يتم التحقق بصريًا من النسخة النهائية في Chrome.
