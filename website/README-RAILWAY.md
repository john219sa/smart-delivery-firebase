# رفع موقع Waslet على Railway

## 1. ارفع الملفات على GitHub
```
git add website
git commit -m "Add Waslet landing page"
git push
```

## 2. اربط الريبو
1. افتح https://railway.com/new واختار **Website**.
2. اربط حساب GitHub واختار `john219sa/smart-delivery-firebase`.

## 3. حدد الفولدر
من **Settings** الخاصة بالخدمة، خلي **Root Directory** = `website`، وبعدين اعمل Deploy.
تأكد إن Railway متعرف على الموقع كـ Static.

## 4. الدومين
Website بياخد دومين `*.up.railway.app` تلقائي. تلاقيه في إعدادات الخدمة.

## 5. رابط الـ APK
1. اعمل ريبو **public** منفصل للـ Releases فقط (من غير كود أو مفاتيح).
2. ارفع ملف الـ APK في Release.
3. انسخ رابط الملف وحطه في أول `js/main.js`:
```js
const APK_DOWNLOAD_URL = "الرابط هنا";
```

## 6. التحديث
عدّل الملفات ثم `git add website` و `git commit` و `git push`، وRailway هينشر التعديل.
