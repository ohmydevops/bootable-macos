<div dir="rtl" align="right">

# چطور بدون مک دوم دوباره macOS نصب کردم؟

**فارسی** · [English](README.md) · [Türkçe](README.tr.md)

## خلاصه (TL;DR)

**با یک بار دانلود فایل ۲۰ گیگابایتی، از طریق اوبونتو و کابل USB-C روی مک‌بوک ایر M4 دوباره macOS نصب کردم.**

رمز مک را فراموش کرده بودم و کلید بازیابی نداشتم. بعد از پاک کردن مک، انگار با هر قطعی اینترنت دانلود از اول شروع می‌شد. [روش اپل](https://support.apple.com/en-us/108900) مک دوم می‌خواست، پس لپ‌تاپ ویندوزی‌ام را با فلش اوبونتو بالا آوردم. برای دریافت ابزارها و تأیید اپل هنوز اینترنت لازم بود.

**این روش همهٔ اطلاعات مک را پاک می‌کند.** اگر فقط رمز را فراموش کرده‌اید، اول [بازیابی رمز](https://support.apple.com/en-us/102633) را امتحان کنید. ممکن است برای فعال‌سازی دوباره به حساب اپل خودتان نیاز داشته باشید.

## ۱. آماده‌سازی

یک کامپیوتر رومیزی یا لپ‌تاپ با پردازندهٔ ۶۴ بیتی اینتل یا AMD، اینترنت و یک کابل USB-C با قابلیت شارژ و انتقال داده لازم دارید. برنامهٔ ریستور در اوبونتو اجرا می‌شود.

- **فایل نصب مک را بگیرید.** فایل <code dir="ltr">.ipsw</code> مناسب مدل مک‌تان را که اپل هنوز تأیید می‌کند، روی درایوی ذخیره کنید که در اوبونتو باز می‌شود. من برای مک‌بوک ایر ۱۳ اینچی M4 از [macOS Tahoe 26.6.2 (25G83)](https://updates.cdn-apple.com/2026SummerFCS/fullrestores/140-75212/A2A24B94-1FC1-45A3-93F7-C51B02AF1F4D/UniversalMac_26.6.2_25G83_Restore.ipsw) استفاده کردم (دانلود مستقیم از اپل، ۱۹٫۸ گیگابایت).
- **اوبونتو را اجرا کنید.** اگر از قبل روی کامپیوتر نصب است، وارد آن شوید. در غیر این صورت کامپیوتر را با [فلش اوبونتو](https://ubuntu.com/desktop/docs/en/latest/how-to/create-a-bootable-usb-stick/) روشن کنید و <strong dir="ltr">Try Ubuntu</strong> را بزنید تا بدون نصب اوبونتو وارد آن شوید. به اینترنت وصل شوید.
- در برنامهٔ **Files** اوبونتو پوشهٔ فایل IPSW را باز کنید.

<a id="dfu"></a>

## ۲. اتصال مک و ورود به حالت DFU

هر دو دستگاه را به برق بزنید و دستگاه‌های دیگر اپل را جدا کنید. کابل را مستقیم از کامپیوتر به مک وصل کنید. روی مک‌بوک ایر ۲۰۲۵ از بین دو درگاه USB-C سمت چپ، **درگاهی را انتخاب کنید که از محل اتصال شارژر مغناطیسی دورتر است**. [جای درگاه در مدل‌های دیگر](https://support.apple.com/en-us/120694) را بررسی کنید.

در حالت **DFU** کامپیوتر می‌تواند قبل از بالا آمدن macOS با مک ارتباط بگیرد. روی صفحه‌کلید مک، کنترل چپ، آپشن چپ، شیفت راست و دکمهٔ روشن و خاموش را پیدا کنید.

<img src="docs/keyboard.png" width="660" alt="کنترل چپ، آپشن چپ و شیفت راست زرد هستند. دکمهٔ روشن و خاموش بالای سمت راست آبی است.">

۱. دکمهٔ آبی بالای سمت راست را تا خاموش شدن مک نگه دارید و رها کنید. این کار تا ۱۰ ثانیه طول می‌کشد.

۲. دکمهٔ آبی را یک بار بزنید و رها کنید. **بلافاصله هر چهار کلید را با هم ۱۰ ثانیه نگه دارید.**

۳. سه کلید زرد را رها کنید. **دکمهٔ آبی را همچنان نگه دارید** و حداکثر ۱۰ ثانیه بعد رهایش کنید.

**صفحه باید سیاه بماند.** اگر لوگوی اپل یا صفحهٔ گزینه‌های راه‌اندازی را دیدید، [ترتیب کلیدها](https://support.apple.com/en-us/108900) را بررسی کنید و این مرحله را از اول انجام دهید.

<a id="run"></a>

## ۳. شروع نصب از اوبونتو

[اسکریپت ریستور](https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh) را با کمک <strong dir="ltr">Astra 6.3</strong> نوشتم. ترمینال را با <code dir="ltr">Ctrl + Alt + T</code> باز کنید. دستور **یکی از دو روش** را با <code dir="ltr">Ctrl + Shift + V</code> بچسبانید و اینتر بزنید.

**اجرای مستقیم از گیت‌هاب** با <code dir="ltr">wget</code> که فایل را موقتاً دانلود و اجرا می‌کند.

</div>

<div dir="ltr" align="left">

```bash
(
  script=$(mktemp) || exit 1
  trap 'rm -f -- "$script"' EXIT
  wget -O "$script" https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh &&
    bash "$script"
)
```

</div>

<div dir="rtl" align="right">

**اجرای فایل محلی** — [اسکریپت](https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh) را با نام <code dir="ltr">mac-restore.sh</code> در پوشهٔ **Downloads** ذخیره کنید. اگر کد را دیدید، <code dir="ltr">Ctrl + S</code> بزنید. اگر فایل جای دیگری است، مسیر دستور را تغییر دهید.

</div>

<div dir="ltr" align="left">

```bash
bash ~/Downloads/mac-restore.sh
```

![لپ‌تاپ سمت چپ با کابل USB-C به مک‌بوک سمت راست وصل است.](docs/setup.png)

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
<summary dir="rtl" align="right">تجربهٔ من از نصب <span dir="ltr">macOS 26.6.2</span> روی مک‌بوک ایر M4 با اوبونتو ۲۵٫۰۴</summary>

<p dir="rtl" align="right">لپ‌تاپ <span dir="ltr">MSI Katana 15</span> را با فلش بوت کردم و گزینهٔ <strong dir="ltr">Try Ubuntu</strong> را زدم. بعد مک را با کابل USB-C مستقیم به لپ‌تاپ وصل کردم و با اجرای اسکریپت، macOS را از روی فایل IPSW که قبلاً دانلود کرده بودم با موفقیت نصب کردم.</p>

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
<td dir="rtl" align="right"><span dir="ltr">MSI Katana 15 B13VFK</span></td>
</tr>
<tr>
<td dir="rtl" align="right">فایل اوبونتو</td>
<td dir="rtl" align="right"><code dir="ltr">ubuntu-25.04-desktop-amd64.iso</code></td>
</tr>
<tr>
<td dir="rtl" align="right">فایل نصب مک</td>
<td dir="rtl" align="right"><code dir="ltr">UniversalMac_26.6.2_25G83_Restore.ipsw</code> با حجم ۱۹٬۷۷۲٬۲۳۱٬۵۴۰ بایت</td>
</tr>
<tr>
<td dir="rtl" align="right">سیستم‌عامل نصب‌شده</td>
<td dir="rtl" align="right"><span dir="ltr">macOS 26.6.2</span> با بیلد <code dir="ltr">25G83</code></td>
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
<td dir="rtl" align="right">کامپیوتر مک را شناسایی کرده است. اگر صفحهٔ گزینه‌های راه‌اندازی باز است، مرحلهٔ دوم را تکرار کنید.</td>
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

## پیشگیری از دست رفتن اطلاعات

وقتی دوباره به مک دسترسی داشتید، پشتیبان‌گیری خودکار را با Time Machine فعال کنید. اگر از کلید بازیابی FileVault استفاده می‌کنید، یک کپی از آن را در جای امنی خارج از مک نگه دارید.

</div>
