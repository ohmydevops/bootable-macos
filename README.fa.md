<div dir="rtl" align="right">

# چطور بدون مک دوم روی مک‌بوک ایر M4 دوباره macOS نصب کردم؟

**فارسی** · [English](README.md)

## خلاصه (TL;DR)

رمز مک را فراموش کرده بودم و نصب دوبارهٔ macOS با هر قطعی اینترنت گیر می‌کرد. مک دوم هم نداشتم. **فایل نصب را یک بار دانلود کردم، لپ‌تاپ ویندوزی‌ام را با فلش اوبونتو بالا آوردم و با یک کابل USB-C روی مک دوباره macOS نصب کردم.**

## چرا سراغ لینوکس رفتم؟

کد بازیابی نداشتم و نتوانستم رمز را عوض کنم. مک را پاک کردم، اما موقع نصب معلوم نبود چقدر از فایل دانلود شده. هر بار که اینترنت قطع می‌شد، به نظر می‌رسید دانلود از اول شروع می‌شود.

برای [روش رسمی اپل](https://support.apple.com/en-us/108900) یک مک دیگر لازم داشتم. به فکرم رسید فایل نصب را روی لپ‌تاپم نگه دارم و از لینوکس به مک بفرستم. جواب داد. هنوز برای دریافت ابزارها و تأیید اپل به اینترنت نیاز داشتم، ولی فایل ۲۰ گیگابایتی آماده بود.

![لپ‌تاپ سمت چپ با کابل USB-C به مک‌بوک سمت راست وصل است.](docs/setup.png)

**این روش همهٔ اطلاعات مک را پاک می‌کند.** اگر فقط رمز را فراموش کرده‌اید، اول [بازیابی رمز](https://support.apple.com/en-us/102633) را امتحان کنید. قبل از پاک کردن مک، از فایل‌های مهمتان نسخهٔ پشتیبان بگیرید. ممکن است برای فعال‌سازی دوباره به حساب اپل خودتان نیاز داشته باشید.

من با نسخهٔ قبلی برنامه نصب را انجام دادم. نسخهٔ فعلی فقط در شبیه‌سازی آزمایش شده است.

## ۱. لپ‌تاپ ویندوزی را آماده کنید

برای این مرحله به لپ‌تاپی با پردازندهٔ ۶۴ بیتی اینتل یا AMD نیاز دارید.

- **فایل نصب مک را بگیرید.** نام این فایل به <code dir="ltr">.ipsw</code> ختم می‌شود. نسخه‌ای را از اپل بگیرید که با مدل مک شما سازگار باشد و اپل هنوز نصبش را تأیید کند. فایل را جایی ذخیره کنید که از اوبونتو به آن دسترسی داشته باشید.
- **با [فلش اوبونتو](https://ubuntu.com/desktop/docs/en/latest/how-to/create-a-bootable-usb-stick/) لپ‌تاپ را روشن کنید.** گزینهٔ <strong dir="ltr">Try Ubuntu</strong> را بزنید تا بدون نصب اوبونتو وارد آن شوید. به اینترنت وصل شوید.
- در برنامهٔ <strong dir="ltr">Files</strong> پوشهٔ فایل نصب مک را باز کنید. بعد [برنامهٔ ریستور](https://raw.githubusercontent.com/ohmydevops/bootable-macos/main/mac-restore.sh) را در پوشهٔ <strong dir="ltr">Downloads</strong> اوبونتو ذخیره کنید. اگر متن برنامه در مرورگر باز شد، <code dir="ltr">Ctrl + S</code> را بزنید و نام فایل را <code dir="ltr">mac-restore.sh</code> بگذارید.

<a id="dfu"></a>

## ۲. مک را به لپ‌تاپ وصل کنید

هر دو لپ‌تاپ را به برق بزنید و دستگاه‌های دیگر اپل را جدا کنید. از کابلی استفاده کنید که هم شارژ کند و هم فایل انتقال دهد. روی مک‌بوک ایر ۲۰۲۵، کابل را به **درگاه USB-C دورتر از شارژر مغناطیسی** بزنید. [جای درگاه در مدل‌های دیگر](https://support.apple.com/en-us/120694) را بررسی کنید.

حالا باید مک را در حالت **DFU** بگذارید تا لپ‌تاپ بتواند قبل از بالا آمدن macOS با آن ارتباط بگیرد. اول چهار کلید رنگی را پیدا کنید.

<img src="docs/keyboard.png" width="660" alt="کنترل چپ، آپشن چپ و شیفت راست زرد هستند. دکمهٔ روشن و خاموش بالای سمت راست آبی است.">

۱. دکمهٔ آبی بالای سمت راست را تا خاموش شدن مک نگه دارید و رها کنید. این کار تا ۱۰ ثانیه طول می‌کشد.

۲. دکمهٔ آبی را یک بار بزنید و رها کنید. **بلافاصله هر چهار کلید را با هم ۱۰ ثانیه نگه دارید.**

۳. سه کلید زرد را رها کنید. **دکمهٔ آبی را همچنان نگه دارید** و حداکثر ۱۰ ثانیه بعد رهایش کنید.

**صفحه باید سیاه بماند.** اگر لوگوی اپل یا صفحهٔ گزینه‌های راه‌اندازی را دیدید، [ترتیب کلیدها](https://support.apple.com/en-us/108900) را بررسی کنید و این مرحله را از اول انجام دهید.

<a id="run"></a>

## ۳. نصب را از اوبونتو شروع کنید

روی لپ‌تاپ دوم <code dir="ltr">Ctrl + Alt + T</code> را بزنید. در پنجره‌ای که باز می‌شود، دستور زیر را با <code dir="ltr">Ctrl + Shift + V</code> بچسبانید و اینتر بزنید.

</div>

<div dir="ltr" align="left">

```bash
bash ~/Downloads/mac-restore.sh
```

</div>

<div dir="rtl" align="right">

- اگر برنامه برای نصب ابزارهای لازم روی اوبونتو اجازه خواست، <code dir="ltr">y</code> را وارد کنید و اینتر بزنید.
- برنامه اتصال مک را بررسی می‌کند و دنبال فایل نصب می‌گردد. اگر چند فایل دیدید، شمارهٔ فایل درست را بزنید. اگر چیزی پیدا نشد، مسیر کامل فایل را وارد کنید.
- **وقتی پیام <code dir="ltr">ERASE MAC</code> را دیدید، نام فایل و مک متصل را دوباره بررسی کنید.** برای لغو، فقط اینتر بزنید. برای پاک کردن مک و شروع نصب، همان عبارت را تایپ کنید و اینتر بزنید. اگر دوباره تأیید خواست، <code dir="ltr">YES</code> را وارد کنید.

تا وقتی برنامه تمام نشده و صفحهٔ تنظیمات اولیهٔ مک را ندیده‌اید، کابل و برق را جدا نکنید. اگر خطا دیدید، برنامه را دوباره اجرا نکنید تا مطمئن شوید کار قبلی متوقف شده است.

</div>

<div dir="rtl" align="right" id="help">

<h2 dir="rtl" align="right">پرسش‌های رایج</h2>

<details dir="rtl" align="right">
<summary dir="rtl" align="right">این روش روی چه دستگاهی جواب داد؟</summary>

<table dir="rtl">
<tr>
<th dir="rtl" align="right">دستگاه یا فایل</th>
<th dir="rtl" align="right">مشخصات</th>
</tr>
<tr>
<td dir="rtl" align="right">مک مقصد</td>
<td dir="rtl" align="right">مک‌بوک ایر ۱۳ اینچی M4 مدل ۲۰۲۵</td>
</tr>
<tr>
<td dir="rtl" align="right">لپ‌تاپ میزبان</td>
<td dir="rtl" align="right">MSI Katana 15 B13VFK در حالت Try Ubuntu</td>
</tr>
<tr>
<td dir="rtl" align="right">فایل اوبونتو</td>
<td dir="rtl" align="right"><code dir="ltr">ubuntu-25.04-desktop-amd64.iso</code></td>
</tr>
<tr>
<td dir="rtl" align="right">فایل اپل</td>
<td dir="rtl" align="right"><code dir="ltr">UniversalMac_26.6.2_25G83_Restore.ipsw</code> با حجم ۱۹٬۷۷۲٬۲۳۱٬۵۴۰ بایت</td>
</tr>
<tr>
<td dir="rtl" align="right">نتیجه</td>
<td dir="rtl" align="right">نصب موفق macOS 26.6.2 با بیلد <code dir="ltr">25G83</code></td>
</tr>
<tr>
<td dir="rtl" align="right">اتصال</td>
<td dir="rtl" align="right">کابل مستقیم USB-C با قابلیت انتقال داده. هنگام عیب‌یابی، DFU از طریق Debug USB تأیید شد.</td>
</tr>
</table>

[پشتیبانی اوبونتو ۲۵٫۰۴ تمام شده است](https://lists.ubuntu.com/archives/ubuntu-announce/2026-January/000320.html). برای شروع، نسخه‌ای را بگیرید که هنوز پشتیبانی می‌شود. نصب روی مدل‌ها و نسخه‌های دیگر را امتحان نکرده‌ام.

</details>

<details dir="rtl" align="right">
<summary dir="rtl" align="right">اگر نصب متوقف شد چه کنم؟</summary>

<p dir="rtl" align="right">اگر پیام خطا مربوط به ارتباط با اپل بود، ساعت و اینترنت اوبونتو را بررسی کنید. اگر چند دقیقه پیام تازه‌ای ندیدید، کابل را نکشید. ممکن است نصب هنوز ادامه داشته باشد.</p>

</details>

<details dir="rtl" align="right">
<summary dir="rtl" align="right">کد کنار نام مک چه معنایی دارد؟</summary>

<table dir="rtl">
<tr>
<th dir="rtl" align="right">شناسهٔ USB</th>
<th dir="rtl" align="right">معنی و اقدام بعدی</th>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1905</code></td>
<td dir="rtl" align="right">لپ‌تاپ مک را دیده است. اگر صفحهٔ گزینه‌های راه‌اندازی باز است، مرحلهٔ دوم را تکرار کنید.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:f014</code></td>
<td dir="rtl" align="right">حالت میانی Port DFU. اسکریپت باید <code dir="ltr">Port DFU Mode</code> را تأیید کند.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1227</code></td>
<td dir="rtl" align="right">حالت معمول DFU. اسکریپت این حالت را بررسی می‌کند.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1881</code></td>
<td dir="rtl" align="right">رابط عیب‌یابی KIS. فقط وقتی ادامه دهید که اسکریپت پیام <code dir="ltr">DFU Mode via Debug USB (KIS)</code> بدهد.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1280–1283</code></td>
<td dir="rtl" align="right">حالت Recovery. توقف کنید. مرحلهٔ پاک‌سازی به DFU یا Port DFU نیاز دارد.</td>
</tr>
</table>

</details>

<details dir="rtl" align="right">
<summary dir="rtl" align="right">اگر نام فایل نصب عوض شده باشد چه می‌شود؟</summary>

<p dir="rtl" align="right">برنامه نسخهٔ سیستم‌عامل را از داخل فایل هم می‌خواند. اگر نام فایل با محتوایش فرق داشت، قبل از تأیید نصب مطمئن شوید فایل درست را انتخاب کرده‌اید.</p>

<p dir="rtl" align="right">برای بررسی اختیاری سلامت دانلود، می‌توانید مقدار معتبر SHA-256 فایل را پیش از اجرا در متغیر <code dir="ltr">MAC_IPSW_SHA256</code> قرار دهید. اگر مقدارها یکسان نبودند، نصب را لغو کنید.</p>

</details>

<details dir="rtl" align="right">
<summary dir="rtl" align="right">چطور برنامه را بدون مک آزمایش کنم؟</summary>

<p dir="rtl" align="right">در لینوکس، از پوشهٔ اصلی پروژه <code dir="ltr">bash tests/run.sh</code> را اجرا کنید. تست‌ها از فایل‌های نمونه و ابزارهای شبیه‌سازی‌شده استفاده می‌کنند.</p>

</details>

</div>
