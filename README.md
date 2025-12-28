# KeyFlow

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS%2013%2B-blue" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5.9-orange" alt="Swift">
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License">
</p>

**KeyFlow** is a professional keyboard customization app for macOS. Remap your keyboard shortcuts easily - perfect for Windows users switching to Mac!

**KeyFlow**, macOS icin profesyonel bir klavye ozellestirme uygulamasidir. Klavye kisayollarinizi kolayca yeniden eslestirin - Windows'tan Mac'e gecen kullanicilar icin mukemmel!

---

## Features / Ozellikler

### English
- **Windows-style shortcuts**: Use Ctrl+C, Ctrl+V, Ctrl+Z like on Windows
- **F-key mappings**: F5 for refresh, F11/F12 for screenshots
- **Custom mappings**: Create your own keyboard shortcuts
- **App launcher**: Open applications with keyboard shortcuts
- **Shell commands**: Run terminal commands with key combinations
- **Multi-language**: English and Turkish interface
- **Auto-start**: Automatically detects permission changes

### Turkce
- **Windows tarzi kisayollar**: Ctrl+C, Ctrl+V, Ctrl+Z gibi Windows kisayollarini kullanin
- **F tusu eslestirmeleri**: F5 ile yenileme, F11/F12 ile ekran goruntusu
- **Ozel eslestirmeler**: Kendi klavye kisayollarinizi olusturun
- **Uygulama baslatici**: Klavye kisayollariyla uygulama acin
- **Kabuk komutlari**: Tus kombinasyonlariyla terminal komutlari calistirin
- **Coklu dil**: Ingilizce ve Turkce arayuz
- **Otomatik baslatma**: Izin degisikliklerini otomatik algilar

---

## Download / Indirme

### [Download Latest Release / Son Surumu Indir](../../releases/latest)

Or download directly: `KeyFlow-v1.0.zip`

---

## Installation / Kurulum

### English

1. **Download** `KeyFlow-v1.0.zip`
2. **Extract** the ZIP file
3. **Move** `KeyFlow.app` to `/Applications` folder
4. **Open** the application
5. **Grant permissions** when prompted:
   - Go to **System Settings - Privacy & Security - Accessibility**
   - Enable **KeyFlow**
   - Go to **System Settings - Privacy & Security - Input Monitoring**
   - Enable **KeyFlow**
6. The app will **automatically activate** once permissions are granted!

### Turkce

1. `KeyFlow-v1.0.zip` dosyasini **indirin**
2. ZIP dosyasini **acin**
3. `KeyFlow.app`'i `/Applications` klasorune **tasiyin**
4. Uygulamayi **acin**
5. Istendiginde **izinleri verin**:
   - **Sistem Ayarlari - Gizlilik ve Guvenlik - Erisilebilirlik**'e gidin
   - **KeyFlow**'u etkinlestirin
   - **Sistem Ayarlari - Gizlilik ve Guvenlik - Giris Izleme**'ye gidin
   - **KeyFlow**'u etkinlestirin
6. Izinler verildiginde uygulama **otomatik olarak aktif olacak**!

---

## Default Shortcuts / Varsayilan Kisayollar

### Basic / Temel

| Windows Shortcut | Mac Action | Description |
|-----------------|------------|-------------|
| `Ctrl+C` | `Cmd+C` | Copy / Kopyala |
| `Ctrl+V` | `Cmd+V` | Paste / Yapistir |
| `Ctrl+X` | `Cmd+X` | Cut / Kes |
| `Ctrl+Z` | `Cmd+Z` | Undo / Geri Al |
| `Ctrl+Y` | `Cmd+Shift+Z` | Redo / Ileri Al |
| `Ctrl+A` | `Cmd+A` | Select All / Tumunu Sec |
| `Ctrl+S` | `Cmd+S` | Save / Kaydet |
| `Ctrl+F` | `Cmd+F` | Find / Bul |
| `Ctrl+N` | `Cmd+N` | New / Yeni |
| `Ctrl+O` | `Cmd+O` | Open / Ac |
| `Ctrl+P` | `Cmd+P` | Print / Yazdir |
| `Ctrl+W` | `Cmd+W` | Close Tab / Sekme Kapat |
| `Ctrl+T` | `Cmd+T` | New Tab / Yeni Sekme |
| `Ctrl+L` | `Cmd+L` | Address Bar / Adres Cubugu |
| `Ctrl+R` | `Cmd+R` | Refresh / Yenile |

### F Keys / F Tuslari

| Shortcut | Action | Description |
|----------|--------|-------------|
| `F5` | `Cmd+Shift+R` | Hard Refresh |
| `F11` | `Cmd+Shift+Ctrl+4` | Screenshot (Selection) |
| `F12` | `Cmd+Shift+Ctrl+3` | Screenshot (Full Screen) |

### Advanced / Gelismis

| Shortcut | Action | Description |
|----------|--------|-------------|
| `Ctrl+Shift+T` | `Cmd+Shift+T` | Reopen Closed Tab |
| `Ctrl+Shift+N` | `Cmd+Shift+N` | Incognito Window |
| `Alt+F4` | `Cmd+Q` | Quit Application |
| `Ctrl+Shift+Esc` | Open Activity Monitor | Task Manager |

---

## Usage / Kullanim

### English

1. **Toggle On/Off**: Use the switch in the sidebar to enable/disable KeyFlow
2. **Add Custom Mapping**: Click "Add New" button to create your own shortcuts
3. **Enable/Disable Individual Mappings**: Toggle each mapping on/off
4. **Delete Mappings**: Click the trash icon to remove a mapping
5. **Search**: Use the search bar to find specific mappings
6. **Change Language**: Use the dropdown in the header to switch between English and Turkish

### Turkce

1. **Acma/Kapama**: Yan paneldeki dugmeyi kullanarak KeyFlow'u etkinlestirin/devre disi birakin
2. **Ozel Eslestirme Ekle**: Kendi kisayollarinizi olusturmak icin "Yeni Ekle" dugmesine tiklayin
3. **Tek Tek Eslestirmeleri Etkinlestir/Devre Disi Birak**: Her eslestirmeyi acip kapatin
4. **Eslestirmeleri Sil**: Bir eslestirmeyi kaldirmak icin cop kutusu simgesine tiklayin
5. **Arama**: Belirli eslestirmeleri bulmak icin arama cubugunu kullanin
6. **Dil Degistir**: Ingilizce ve Turkce arasinda gecis yapmak icin basliktaki acilir menuyu kullanin

---

## Requirements / Gereksinimler

- macOS 13.0 (Ventura) or later / veya ustu
- Apple Silicon or Intel Mac

---

## Permissions / Izinler

KeyFlow requires the following permissions to function:

KeyFlow'un calismasi icin asagidaki izinler gereklidir:

| Permission | Reason |
|------------|--------|
| **Accessibility** | To intercept and remap keyboard events / Klavye olaylarini yakalamak ve yeniden eslestirmek icin |
| **Input Monitoring** | To monitor keyboard input / Klavye girisini izlemek icin |

---

## Troubleshooting / Sorun Giderme

### English

**App keeps asking for permission:**
1. Remove KeyFlow from Accessibility settings
2. Remove KeyFlow from Input Monitoring settings
3. Restart the app
4. Re-grant both permissions

**Shortcuts not working:**
1. Make sure KeyFlow shows "Active" status
2. Check if the specific mapping is enabled (toggle is on)
3. Verify both Accessibility and Input Monitoring permissions are granted

### Turkce

**Uygulama surekli izin istiyor:**
1. KeyFlow'u Erisilebilirlik ayarlarindan kaldirin
2. KeyFlow'u Giris Izleme ayarlarindan kaldirin
3. Uygulamayi yeniden baslatin
4. Her iki izni de tekrar verin

**Kisayollar calismiyor:**
1. KeyFlow'un "Aktif" durumunu gosterdiginden emin olun
2. Ilgili eslestirmenin etkin oldugunu kontrol edin (dugme acik)
3. Hem Erisilebilirlik hem de Giris Izleme izinlerinin verildigini dogrulayin

---

## Building from Source / Kaynaktan Derleme

```bash
# Clone the repository
git clone https://github.com/Bihruze/keyflow.git
cd keyflow

# Build release version
swift build -c release

# Create app bundle
mkdir -p KeyFlow.app/Contents/MacOS
mkdir -p KeyFlow.app/Contents/Resources
cp .build/release/KeyFlow KeyFlow.app/Contents/MacOS/

# Sign the app
codesign --force --deep --sign - KeyFlow.app
```

---

## License / Lisans

MIT License - See [LICENSE](LICENSE) file for details.

---

## Contributing / Katkida Bulunma

Contributions are welcome! Please feel free to submit a Pull Request.

Katkilarinizi bekliyoruz! Lutfen Pull Request gondermekten cekinmeyin.

---

## Support / Destek

If you encounter any issues or have suggestions, please [open an issue](../../issues).

Herhangi bir sorunla karsilasirseniz veya onerileriniz varsa, lutfen [bir issue acin](../../issues).

---

<p align="center">
  Made with love for the Mac community
  <br>
  Mac toplulugu icin sevgiyle yapildi
</p>
