# İkinci bir Mac olmadan macOS’i nasıl yeniden kurdum?

[English](README.md) · [فارسی](README.fa.md) · **Türkçe**

## Kısaca

**20 GB’lık dosyayı bir kez indirdim ve Ubuntu üzerinden USB-C kablosuyla M4 MacBook Air’ime macOS’i yeniden kurdum.**

Parolamı unutmuştum ve kurtarma anahtarım yoktu. Mac’i sildikten sonra internet her kesildiğinde indirme başa dönüyor gibiydi. [Apple’ın yöntemi](https://support.apple.com/en-us/108900) ikinci bir Mac gerektiriyordu. Ben de Windows yüklü dizüstü bilgisayarımı bir Ubuntu USB belleğinden başlattım. Araçları indirmek ve Apple’dan onay almak için yine internet gerekiyordu.

**Bu işlem Mac’inizdeki tüm verileri siler.** Parolanızı unuttuysanız önce [parolanızı sıfırlamayı deneyin](https://support.apple.com/en-us/102633). Mac’i yeniden etkinleştirmek için Apple Hesabınız gerekebilir.

## 1. Hazırlık

64 bit Intel veya AMD işlemcili bir bilgisayar, internet bağlantısı ve hem şarj hem veri aktarımını destekleyen bir USB-C kablosu gerekir. İşlem Ubuntu’da yapılır.

- **Mac’iniz için geri yükleme dosyasını indirin.** Apple’ın hâlâ imzaladığı, modelinize uygun bir `.ipsw` dosyası seçin. Dosyayı Ubuntu’dan erişebileceğiniz bir sürücüye kaydedin. 13 inç M4 MacBook Air’imde [macOS Tahoe 26.6.2 (25G83)](https://updates.cdn-apple.com/2026SummerFCS/fullrestores/140-75212/A2A24B94-1FC1-45A3-93F7-C51B02AF1F4D/UniversalMac_26.6.2_25G83_Restore.ipsw) kullandım (Apple’dan doğrudan indirme, 19,8 GB).
- **Ubuntu’yu başlatın.** Zaten kuruluysa oturum açın. Değilse bilgisayarı [Ubuntu USB belleğinden](https://ubuntu.com/desktop/docs/en/latest/how-to/create-a-bootable-usb-stick/) başlatın ve kurulum yapmadan kullanmak için **Try Ubuntu** seçeneğini seçin. İnternete bağlanın.
- Ubuntu’da **Dosyalar** uygulamasından IPSW dosyasının bulunduğu klasörü açın.

<a id="dfu"></a>

## 2. Mac’i bağlayın ve DFU moduna alın

Her iki bilgisayarı da güç kaynağına bağlayın. Diğer Apple aygıtlarını çıkarın ve iki bilgisayarı USB-C kablosuyla doğrudan birbirine bağlayın. 2025 MacBook Air’de **manyetik şarj bağlantı noktasına daha uzak olan USB-C girişini** kullanın. [Diğer modeller için doğru girişi kontrol edin](https://support.apple.com/en-us/120694).

**DFU modu**, macOS başlamadan önce bilgisayarın Mac ile iletişim kurmasını sağlar. Önce görseldeki dört tuşu bulun.

<img src="docs/keyboard.png" width="660" alt="Sol Control, sol Option ve sağ Shift sarı, sağ üstteki Touch ID ise mavi renkle işaretlenmiştir.">

1. Sağ üstte maviyle gösterilen güç düğmesini Mac kapanana kadar en fazla 10 saniye basılı tutup bırakın.
2. Güç düğmesine bir kez basıp bırakın. **Hemen ardından dört tuşu birlikte 10 saniye basılı tutun.**
3. Sarı tuşları bırakın. **Güç düğmesini en fazla 10 saniye daha basılı tutup** bırakın.

**Ekran siyah kalmalı.** Apple logosunu veya başlangıç seçeneklerini görürseniz [Apple’ın belirttiği tuş sırasını](https://support.apple.com/en-us/108900) kontrol edip bu adımı tekrarlayın.

<a id="run"></a>

## 3. Geri yüklemeyi Ubuntu’dan başlatın

[Geri yükleme betiğini](https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh) **Astra 6.3** yardımıyla yazdım. **Ctrl + Alt + T** ile terminali açın. Aşağıdaki komutlardan **yalnızca birini** **Ctrl + Shift + V** ile yapıştırıp Enter’a basın.

**Doğrudan GitHub’dan çalıştırın.** Bu komut `wget` ile geçici bir kopya indirip çalıştırır.

```bash
(
  script=$(mktemp) || exit 1
  trap 'rm -f -- "$script"' EXIT
  wget -O "$script" https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh &&
    bash "$script"
)
```

**Yerel bir kopya çalıştırın.** [Betiği](https://raw.githubusercontent.com/ohmydevops/bootable-macos/ae7b1afa5bd949eb1c2a0d9e9e11123743a15cbf/mac-restore.sh) **İndirilenler** klasörüne `mac-restore.sh` adıyla kaydedin. Kod açılırsa **Ctrl + S** tuşlarına basın. Klasörünüzün adı veya konumu farklıysa komuttaki yolu değiştirin.

```bash
bash ~/Downloads/mac-restore.sh
```

![Soldaki Ubuntu bilgisayarı sağdaki MacBook’a doğrudan USB-C kablosuyla bağlı.](docs/setup.png)

- Ubuntu’ya araçların kurulması için onay istenirse `y` yazıp Enter’a basın.
- Betik bağlantıyı kontrol eder ve kurulum dosyasını arar. Birden fazla dosya listelenirse kullanacağınız dosyanın numarasını girin. Dosya bulunamazsa tam yolunu yazın.
- **`ERASE MAC` istemini gördüğünüzde seçilen dosyayı ve bağlı Mac’i kontrol edin.** İptal etmek için yalnızca Enter’a basın. Mac’i silip kurulumu başlatmak için `ERASE MAC` yazıp Enter’a basın. `YES` ifadesini yalnızca tekrar onay istenirse yazın.

Program bitene ve Mac’te kurulum ekranı görünene kadar güç ve USB kablolarını çıkarmayın. Hata alırsanız betiği yeniden çalıştırmadan önce önceki işlemin durduğundan emin olun.

<a id="help"></a>

## Sık sorulan sorular

<details>
<summary>Ubuntu 25.04 ile M4 MacBook Air’ime macOS 26.6.2’yi nasıl kurdum?</summary>

MSI Katana 15’i USB bellekten başlattım, **Try Ubuntu** seçeneğini seçtim ve Mac’i doğrudan USB-C kablosuyla bağladım. Ardından betiği çalıştırıp diskimdeki IPSW dosyasından macOS’i yeniden kurdum.

| Bileşen | Kullandığım donanım ve yazılım |
| --- | --- |
| Mac | 13 inç MacBook Air, M4 (2025) |
| PC | MSI Katana 15 B13VFK |
| Ubuntu Live | `ubuntu-25.04-desktop-amd64.iso` |
| Geri yükleme dosyası | `UniversalMac_26.6.2_25G83_Restore.ipsw` · 19.772.231.540 bayt |
| Kurulan sistem | macOS 26.6.2 (derleme 25G83) |
| USB | Doğrudan USB-C veri kablosuyla bağlandım. Sorunu araştırırken DFU modunu Debug USB (KIS) üzerinden doğruladım. |

[Ubuntu 25.04 artık desteklenmiyor](https://lists.ubuntu.com/archives/ubuntu-announce/2026-January/000320.html). Yeni bir kurulum için desteklenen bir sürüm seçin. Başka model veya sürüm denemedim.

</details>

<details>
<summary>Geri yükleme takılmış gibi görünüyorsa ne yapmalıyım?</summary>

Hata mesajında Apple’a bağlanılamadığı yazıyorsa Ubuntu’nun saatini ve internet bağlantısını kontrol edin. Terminalde yeni satır görünmüyorsa kabloyu çıkarmayın. İşlem hâlâ devam ediyor olabilir.

</details>

<details>
<summary>USB kimlikleri ne anlama geliyor?</summary>

| USB kimliği | Anlamı ve kontrol edilecekler |
| --- | --- |
| `05ac:1905` | USB üzerinden ağ bağlantısı. Kablo veri aktarıyordu ama benim Mac’im başlangıç seçenekleri ekranındaydı. |
| `05ac:f014` | Ara aşama olan Port DFU. Çıktıda `Port DFU Mode` ifadesini arayın. |
| `05ac:1227` | Standart DFU. Betik bunu otomatik olarak kontrol eder. |
| `05ac:1881` | Debug USB (KIS). Yalnızca betik `DFU Mode via Debug USB (KIS)` bildirirse devam edin. |
| `05ac:1280–1283` | Kurtarma modu. Burada durun. Silme işlemi için DFU veya Port DFU gerekir. |

</details>

<details>
<summary>Sürüm ve dosya bütünlüğü nasıl kontrol edilir?</summary>

Betik dosya adını IPSW içindeki sürüm ve derleme bilgileriyle karşılaştırır. Dosyanın adı değiştiyse içindeki bilgileri esas alın. İsteğe bağlı bütünlük kontrolü için betiği çalıştırmadan önce güvenilir bir kaynaktan aldığınız SHA-256 değerini `export` komutuyla `MAC_IPSW_SHA256` ortam değişkenine atayın. Aksi halde bu kontrol atlanır. Değerler uyuşmazsa işlemi iptal edip indirdiğiniz dosyayı kontrol edin.

</details>

<details>
<summary>Mac olmadan çevrimdışı testleri nasıl çalıştırabilirim?</summary>

Linux’ta projenin ana klasöründe `bash tests/run.sh` komutunu çalıştırın. Bash, Python 3, GNU coreutils ve util-linux gerekir. Testlerde küçük örnek dosyalar ve USB ile geri yükleme araçlarını taklit eden programlar kullanılır.

</details>

## İleride veri kaybını önlemek için

Yeniden oturum açabildiğinizde Time Machine ile otomatik yedeklemeyi ayarlayın. FileVault kurtarma anahtarı kullanıyorsanız bir kopyasını Mac’inizden ayrı, güvenli bir yerde saklayın.
