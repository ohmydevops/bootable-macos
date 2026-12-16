<div dir="rtl" align="right">

# چطور مک‌بوک ایر M4 را با اوبونتوی لایو ریستور کردم

**فارسی** · [English](README.md)

## خلاصه (TL;DR)

بعد از فراموش کردن رمز، مک را پاک کردم. با هر قطعی اینترنت به نظر می‌رسید دانلود نصاب از اول شروع می‌شود. فایل **IPSW** (بستهٔ نصب macOS و فریمور) را یک بار جداگانه گرفتم و با اوبونتوی لایو روی لپ‌تاپ دوم و یک کابل USB-C دیتا، **macOS 26.6.2 را روی مک‌بوک ایر M4 نصب کردم.**

- **گزینهٔ ۶ کل مک را پاک می‌کند.** برای امضای اپل هنوز اینترنت لازم است.
- نصب موفق با نسخهٔ قبلی انجام شد. ریستور با [اسکریپت فعلی](mac-restore.sh) فقط شبیه‌سازی شده است.

[ورود به DFU](#dfu) · [اجرای اسکریپت](#run) · [عیب‌یابی](#help)

![فایل روی لپ‌تاپ اوبونتو است و با کابل به مک منتقل می‌شود. برای امضای اپل هنوز اینترنت لازم است.](docs/setup.svg)

### ⚠️ هشدار

**گزینهٔ ۶ همهٔ اطلاعات مک مقصد را پاک می‌کند.** من قبلاً مک را پاک کرده بودم. اگر فقط رمز را فراموش کرده‌اید، اول [راهنمای بازنشانی رمز اپل](https://support.apple.com/en-us/102633) را بخوانید. قبل از پاک کردن، از اطلاعات مهم نسخهٔ پشتیبان بگیرید. این روش فایل‌ها را برنمی‌گرداند و قفل فعال‌سازی را دور نمی‌زند. ممکن است همچنان به حساب اپل متصل به مک نیاز داشته باشید.

## دقیقاً چه ترکیبی جواب داد؟

<details dir="rtl">
<summary dir="rtl">مشخصات سخت‌افزار و نرم‌افزار تست‌شده</summary>

<table dir="rtl">
<tr>
<th dir="rtl" align="right">یک ریستور واقعی و موفق</th>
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

[پشتیبانی Ubuntu 25.04 پایان یافته است](https://lists.ubuntu.com/archives/ubuntu-announce/2026-January/000320.html) و احتمال دارد مخازن نصب بسته‌ها کار نکنند. برای تلاش جدید بهتر است نسخهٔ پشتیبانی‌شدهٔ Ubuntu amd64 را انتخاب کنید. در این مخزن برای مدل‌های دیگر مک، نسخه‌های دیگر اوبونتو یا بیلدهای دیگر macOS نتیجهٔ واقعی ثبت نشده است. ممکن است اپل دیگر بیلد قدیمی را امضا نکند.

</details>

## پیش از اتصال

[روش رسمی اپل](https://support.apple.com/en-us/108900) به یک مک دیگر نیاز دارد. در این روش غیررسمی لینوکس، [idevicerestore](https://github.com/libimobiledevice/idevicerestore) ریستور را انجام می‌دهد و [libirecovery](https://github.com/libimobiledevice/libirecovery) حالت اتصال را می‌خواند. اسکریپت را پیش از اجرا بخوانید چون بسته نصب می‌کند و بعضی ابزارهایی را که از کد منبع می‌سازد با دسترسی مدیریتی اجرا می‌کند.

- هر دو دستگاه را به برق بزنید. مک را با MagSafe شارژ کنید. کابل USB-C باید امکان شارژ و انتقال داده داشته باشد. سایر دستگاه‌های اپل را جدا کنید و پورت‌های USB دیگر مک را خالی بگذارید.
- فایل سازگار با مدل مک را از اپل بگیرید و مطمئن شوید اپل هنوز آن نسخه را امضا می‌کند. درایو باید فایل بالای ۱۹ گیگابایت را بپذیرد. آن را در Files اوبونتو باز کنید و تا پایان متصل نگه دارید. فایل فریمور در این مخزن نیست.
- برای دانلود ابزارها و ارتباط با **TSS** اینترنت لازم است. TSS سرویس اپل برای تأیید و امضای فریمور مخصوص دستگاه است. با فایل محلی، دانلود بزرگ را از قبل انجام می‌دهید. امضا و فعال‌سازی همچنان ممکن است به اینترنت نیاز داشته باشند.

<a id="dfu"></a>

## ورود به DFU روی این مدل

**DFU** مخفف Device Firmware Update است. در این حالت لپ‌تاپ میزبان پیش از بالا آمدن macOS با مک ارتباط می‌گیرد. صفحهٔ مک خاموش هم سیاه است، پس حالت دستگاه را از روی USB بررسی کنید.

![در نمای لبهٔ چپ، پورت دورتر از مگ‌سیف را انتخاب کنید. سه کلید زرد کنترل چپ، آپشن چپ و شیفت راست هستند. کلید سبز پاور است.](docs/dfu.svg)

۱. مستقیم به لبهٔ چپ مک نگاه کنید. روی ایر ۲۰۲۵، پورت USB-C سمت راست که از MagSafe دورتر است برای DFU استفاده می‌شود. [جای پورت در مدل‌های دیگر](https://support.apple.com/en-us/120694) را بررسی کنید.

۲. کابل متصل بماند. دکمهٔ Touch ID یا همان پاور را حداکثر ۱۰ ثانیه تا خاموش شدن مک بگیرید و رها کنید.

۳. پاور را یک بار بزنید و رها کنید. بلافاصله **Control چپ، Option چپ، Shift راست و پاور** را با هم حدود ۱۰ ثانیه نگه دارید.

۴. سه کلید زرد را رها کنید و فقط پاور را تا ۱۰ ثانیهٔ دیگر نگه دارید. سپس آن را هم رها کنید. صفحه سیاه می‌ماند. با گزینه‌های ۱ و ۳ وضعیت را بررسی کنید.

<details dir="rtl">
<summary dir="rtl">معنی شناسه‌های USB</summary>

<table dir="rtl">
<tr>
<th dir="rtl" align="right">شناسهٔ USB</th>
<th dir="rtl" align="right">معنی و اقدام بعدی</th>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1905</code></td>
<td dir="rtl" align="right">رابط شبکهٔ مک روی USB. کابل دیتا داشت ولی مک من در صفحهٔ گزینه‌های راه‌اندازی بود.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:f014</code></td>
<td dir="rtl" align="right">حالت میانی Port DFU. گزینهٔ ۳ باید <code dir="ltr">Port DFU Mode</code> را تأیید کند.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1227</code></td>
<td dir="rtl" align="right">حالت معمول DFU. با گزینهٔ ۳ تأیید کنید.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1881</code></td>
<td dir="rtl" align="right">رابط عیب‌یابی KIS. فقط وقتی ادامه دهید که گزینهٔ ۳ پیام <code dir="ltr">DFU Mode via Debug USB (KIS)</code> بدهد.</td>
</tr>
<tr>
<td dir="rtl" align="right"><code dir="ltr">05ac:1280–1283</code></td>
<td dir="rtl" align="right">حالت Recovery. توقف کنید. مرحلهٔ پاک‌سازی به DFU یا Port DFU نیاز دارد.</td>
</tr>
</table>

</details>

<a id="run"></a>

## اجرای اسکریپت آزمایشی در Try Ubuntu

[فایل اسکریپت](https://raw.githubusercontent.com/ohmydevops/bootable-macos/main/mac-restore.sh) را در Downloads ذخیره کنید و با کاربر معمولی، بدون sudo، اجرا کنید. برای غیرفعال کردن رنگ‌ها از <code dir="ltr">export NO_COLOR=1</code> استفاده کنید.

<div dir="ltr" align="left">

```bash
cd ~/Downloads
bash mac-restore.sh selftest
bash mac-restore.sh
```

</div>

اگر بیلد شما <code dir="ltr">25G83</code> نیست، پیش از اجرا هش SHA-256 همان بیلد را از منبع معتبر بگیرید و در متغیر محیطی <code dir="ltr">MAC_IPSW_SHA256</code> قرار دهید.

<table dir="rtl">
<tr>
<th dir="rtl" align="right">ترتیب</th>
<th dir="rtl" align="right">عملکرد</th>
</tr>
<tr>
<td dir="rtl" align="right"><strong>۸</strong></td>
<td dir="rtl" align="right">آزمایش TSS بدون مشخصات مک. اگر اوبونتو به گواهی اعتماد نکند ولی آزمایش با <a href="https://www.apple.com/certificateauthority/">گواهی ریشهٔ اپل</a> موفق باشد، نوشتن <code dir="ltr">INSTALL</code> گواهی را به مخزن اعتماد <strong>کل اوبونتو</strong> اضافه می‌کند. این کار اختیاری است و فقط برای محیط لایو موقت پیشنهاد می‌شود. برای لغو Enter بزنید.</td>
</tr>
<tr>
<td dir="rtl" align="right"><strong>۱</strong></td>
<td dir="rtl" align="right">شناسایی حالت USB. اگر ابزار <code dir="ltr">lsusb</code> موجود نبود، ۲ و سپس دوباره ۱ را اجرا کنید.</td>
</tr>
<tr>
<td dir="rtl" align="right"><strong>۲</strong></td>
<td dir="rtl" align="right">نصب وابستگی‌ها با apt و ساخت نسخه‌های مشخص ابزارها در <code dir="ltr">~/mac-restore-v9</code></td>
</tr>
<tr>
<td dir="rtl" align="right"><strong>۳</strong></td>
<td dir="rtl" align="right">تست نمایش خروجی ترمینال، سرویس ارتباط USB و حالت مک. ممکن است سرویس <code dir="ltr">usbmuxd</code> را اجرا کند.</td>
</tr>
<tr>
<td dir="rtl" align="right"><strong>۴</strong></td>
<td dir="rtl" align="right">نمایش اطلاعات داخل فایل IPSW. بیلد و مدل را بررسی کنید. اگر چند فایل دارید در مرحلهٔ ۶ انتخاب را دوباره بررسی کنید.</td>
</tr>
<tr>
<td dir="rtl" align="right"><strong>۶</strong></td>
<td dir="rtl" align="right"><strong>پاک‌سازی کامل</strong>. فایل دوباره انتخاب و هش آن بررسی می‌شود. مقصد را بررسی کنید. فقط اگر آمادهٔ حذف همهٔ داده‌ها هستید <code dir="ltr">ERASE MAC</code> بنویسید. ممکن است نوشتن فوراً آغاز شود. اگر خود ابزار هم پرسید، <code dir="ltr">YES</code> تأیید پاک‌سازی است.</td>
</tr>
</table>

اگر بررسی‌ای ناموفق بود، ادامه ندهید. تا پایان عملیات برق و کابل را متصل نگه دارید. پیش از جداسازی، خروجی ابزار و صفحهٔ راه‌اندازی اولیهٔ مک را بررسی کنید. بعد از خطا گزینهٔ ۶ را پشت سر هم تکرار نکنید.

<a id="help"></a>

<details dir="rtl">
<summary dir="rtl">عیب‌یابی امضای اپل، ترمینال و گزارش‌ها</summary>

- **خطای ارتباط با اپل** — در تست من، گواهی‌های پیش‌فرض اوبونتو خطای ۱۹ دادند ولی گواهی ریشهٔ اپل جواب داد. گزینهٔ ۷ فقط تست می‌کند. پاسخ HTTP 200 با TSS 94 یعنی سرور به درخواست عمداً ناقص جواب داده است. صدور امضای واقعی هنوز مشخص نیست. گزینهٔ ۹ با تأیید <code dir="ltr">REMOVE</code> گواهی اضافه‌شده توسط همین نسخه را حذف می‌کند. اگر محیط لایو تغییرات را ذخیره کند، گواهی ممکن است بعد از ری‌استارت باقی بماند.
- **قطع نمایش خروجی** — قبل از تلاش دوباره بررسی کنید که <code dir="ltr">idevicerestore</code> هنوز در حال اجرا نباشد.
- **گزارش‌ها** — گزینهٔ ۵ گزارش‌ها را نشان می‌دهد. قبل از انتشار، شماره‌سریال، ECID یا شناسهٔ تراشه، مسیرهای شخصی و مشخصات حساب را بررسی و حذف کنید. فیلتر خودکار ممکن است همه را نگیرد. گزینهٔ ۰ خروج است.

</details>

[مجوز](LICENSE) · فریمور و ابزارهای دیگر تابع شرایط مجوز خودشان هستند.

</div>
