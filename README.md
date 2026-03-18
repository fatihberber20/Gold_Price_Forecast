# Filo Takip - Mobil Filo Yönetim Uygulaması

Flutter ile geliştirilmiş kapsamlı bir mobil filo takip uygulaması.

## Özellikler

### Araç Konum Takibi (GPS)
- Araçların harita üzerinde gerçek zamanlı konumu
- Araç durumu (Aktif, Boşta, Bakımda, Çevrimdışı)
- Hız ve son konum güncellemesi

### Sürücü Yönetimi
- Sürücü listesi ve profil bilgileri
- Durum takibi (Müsait, Sürüyor, Görev Dışı, İzinde)
- Ehliyet bilgileri ve geçerlilik kontrolü
- Performans istatistikleri (sefer sayısı, km, puan)

### Rota Planlama
- Rota oluşturma ve yönetimi
- Çoklu durak desteği
- Gerçek zamanlı ilerleme takibi
- Tahmini varış süreleri

### Yakıt & Bakım Takibi
- Yakıt dolum kayıtları ve grafikler
- Bakım planlama ve takibi
- Geciken bakım uyarıları
- Maliyet raporları

## Teknik Yapı

```
lib/
├── main.dart                  # Uygulama başlangıç noktası
├── models/
│   ├── vehicle.dart           # Araç veri modeli
│   ├── driver.dart            # Sürücü veri modeli
│   ├── route_model.dart       # Rota veri modeli
│   └── maintenance.dart       # Bakım & yakıt modelleri
├── providers/
│   └── fleet_provider.dart    # State yönetimi (Provider)
├── screens/
│   ├── dashboard_screen.dart  # Ana sayfa
│   ├── map_screen.dart        # Harita ekranı
│   ├── drivers_screen.dart    # Sürücüler
│   ├── routes_screen.dart     # Rotalar
│   └── maintenance_screen.dart # Bakım & Yakıt
└── widgets/
    ├── stat_card.dart         # İstatistik kartı
    └── vehicle_card.dart      # Araç kartı
```

## Kullanılan Teknolojiler

- **Flutter** - Cross-platform mobil geliştirme
- **Provider** - State yönetimi
- **Google Maps Flutter** - Harita entegrasyonu
- **Geolocator** - GPS konum servisi
- **FL Chart** - Grafik ve istatistikler
- **Intl** - Tarih/saat formatları (Türkçe)

## Kurulum

```bash
flutter pub get
flutter run
```

### Android İzinleri
- `ACCESS_FINE_LOCATION` - GPS konum
- `ACCESS_COARSE_LOCATION` - Ağ konum
- `INTERNET` - API bağlantısı

## Ekranlar

| Ekran | Açıklama |
|-------|----------|
| Dashboard | Genel istatistikler, araç listesi, maliyet özeti |
| Harita | Araçların gerçek zamanlı harita görünümü |
| Sürücüler | Sürücü listesi ve detay bilgileri |
| Rotalar | Aktif, planlanan ve tamamlanan rotalar |
| Bakım & Yakıt | Servis takibi ve yakıt kayıtları |
