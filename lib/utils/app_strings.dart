import '../models/gps_status.dart';
import '../models/user_settings.dart';

/// Centralized localization strings (Turkish default + English support).
class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  bool get isTr => lang == AppLanguage.tr;

  // App titles & Navigation
  String get appTitle => isTr ? 'Hız Ölçer: Mesafe ve Rakım' : 'SpeedAlt: Speed & Altitude';
  String get navDashboard => isTr ? 'Kokpit' : 'Cockpit';
  String get navMap => isTr ? 'Harita' : 'Map';
  String get navHistory => isTr ? 'Geçmiş' : 'History';
  String get navSettings => isTr ? 'Ayarlar' : 'Settings';
  String get navAbout => isTr ? 'Hakkında' : 'About';

  // Dashboard & HUD
  String get hudModeTooltip => isTr ? 'HUD (Ön Cam Yansıtma) Modu' : 'HUD (Windshield Mirror) Mode';
  String get hudBannerText => isTr
      ? 'ÖN CAM HUD MODU — Telefonu ön konsola yatırın'
      : 'WINDSHIELD HUD MODE — Place phone flat on dashboard';
  String get hudFlipVertical => isTr ? 'Ön Cam (Dikey Ayna)' : 'Windshield (Vertical)';
  String get hudFlipHorizontal => isTr ? 'Yatay Ayna' : 'Horizontal Mirror';
  String get hudRotateLandscape => isTr ? 'Yatay/Dikey' : 'Rotate 90°';
  String get hudExit => isTr ? 'HUD Kapat' : 'Exit HUD';
  String get gpsRefreshLabel => isTr ? 'GPS Yenile' : 'Refresh GPS';
  String get gaugeAnalog => isTr ? 'Kadran' : 'Dial';
  String get gaugeDigital => isTr ? 'Dijital' : 'Digital';
  String get speedGaugeTab => isTr ? 'Hız Kadranı' : 'Speed Dial';
  String get altitudeGaugeTab => isTr ? 'Rakım Kadranı' : 'Altimeter Dial';
  String get altitudeAslLabel => isTr ? 'DENİZ SEVİYESİ RAKIM' : 'ALTITUDE (ASL)';
  String get climbingStatus => isTr ? '▲ YÜKSELİYOR' : '▲ CLIMBING';
  String get descendingStatus => isTr ? '▼ ALÇALIYOR' : '▼ DESCENDING';
  String get levelAltitudeStatus => isTr ? '● SABİT İRTİFA' : '● LEVEL ALTITUDE';
  String get swipeGaugeHint => isTr ? 'Sağa/sola kaydırarak kadran değiştirin' : 'Swipe left/right to switch gauges';
  String get introSkipHint => isTr ? 'Geçmek için dokun ➔' : 'Tap to skip ➔';
  String get introTelemetryBoot => isTr ? '3D GPS & İRTİFA SİSTEMİ BAŞLATILIYOR' : '3D GPS & ALTIMETER SYSTEM INITIALIZING';
  String get introSubtitleRibbon => isTr ? 'MESAFE VE RAKIM' : 'DISTANCE & ALTITUDE';
  String get speedLimitLabel => isTr ? 'LİMİT' : 'LIMIT';
  String get speedLimitExceeded => isTr ? 'HIZ SINIRI AŞILDI!' : 'SPEED LIMIT EXCEEDED!';
  String get currentSpeedLabel => isTr ? 'ANLIK HIZ' : 'CURRENT SPEED';
  String get compassLabel => isTr ? 'YÖN' : 'HEADING';
  String get gForceLabel => isTr ? 'İVME' : 'ACCEL';

  // Altitude & Elevation
  String get altitudeTitle => isTr ? 'Rakım (İrtifa)' : 'Altitude';
  String get lowPrecision => isTr ? 'Düşük hassasiyet' : 'Low precision';
  String get lowPrecisionTooltip => isTr
      ? 'Dikey GPS doğruluk payı şu an yüksek (±25m üzeri)'
      : 'Vertical GPS accuracy is currently low (> ±25m)';
  String get minAlt => isTr ? 'Min' : 'Min';
  String get maxAlt => isTr ? 'Maks' : 'Max';
  String get elevationGain => isTr ? 'Tırmanış' : 'Ascent';
  String get elevationLoss => isTr ? 'İniş' : 'Descent';

  // Stat cards
  String get avgSpeed => isTr ? 'Ortalama Hız' : 'Average Speed';
  String get maxSpeed => isTr ? 'Maksimum Hız' : 'Maximum Speed';
  String get distance => isTr ? 'Mesafe' : 'Distance';
  String get duration => isTr ? 'Süre' : 'Duration';
  String get movingTime => isTr ? 'Hareket Süresi' : 'Moving Time';
  String get telemetryChartTitle => isTr ? 'CANLI HIZ & İRTİFA TELEMETRİSİ' : 'LIVE SPEED & ALTITUDE TELEMETRY';
  String get speedSeries => isTr ? 'Hız' : 'Speed';
  String get altitudeSeries => isTr ? 'Rakım' : 'Altitude';

  // Trip Controls
  String get startTrip => isTr ? 'SÜRÜŞÜ BAŞLAT' : 'START TRIP';
  String get pauseTrip => isTr ? 'DURAKLAT' : 'PAUSE';
  String get resumeTrip => isTr ? 'DEVAM ET' : 'RESUME';
  String get stopTrip => isTr ? 'BİTİR' : 'FINISH';
  String get resetTrip => isTr ? 'SIFIRLA / YENİ SÜRÜŞ' : 'RESET / NEW TRIP';
  String get resetDialogTitle => isTr ? 'Mevcut sürüş verileri sıfırlansın mı?' : 'Reset current trip data?';
  String get resetDialogContent => isTr
      ? 'Sürüşünüz geçmişe kaydedildi. Mevcut mesafe, süre ve maksimum hız sayaçları yeni sürüş için sıfırlanacak.'
      : 'Your trip has been saved to history. Current distance, duration, and max speed counters will be cleared.';
  String get cancel => isTr ? 'İptal' : 'Cancel';
  String get confirmReset => isTr ? 'Sıfırla' : 'Reset';

  // GPS Status Badge
  String get gpsAccuracyPrefix => isTr ? 'Hassasiyet' : 'Accuracy';
  String get latitudeShort => isTr ? 'Enlem' : 'Lat';
  String get longitudeShort => isTr ? 'Boylam' : 'Lon';

  String gpsStatusLabel(GpsStatus status) {
    switch (status) {
      case GpsStatus.searching:
        return isTr ? 'GPS Sinyali Aranıyor...' : 'Searching for GPS...';
      case GpsStatus.ready:
        return isTr ? 'GPS Aktif' : 'GPS Active';
      case GpsStatus.poorSignal:
        return isTr ? 'Zayıf GPS Sinyali' : 'Poor GPS Signal';
      case GpsStatus.disabled:
        return isTr ? 'Konum Kapalı' : 'Location Disabled';
      case GpsStatus.permissionDenied:
        return isTr ? 'Konum İzni Gerekli' : 'Permission Denied';
      case GpsStatus.permissionPermanentlyDenied:
        return isTr ? 'Konum İzni Gerekli' : 'Permission Required';
    }
  }

  // Permission Dialog
  String permissionTitle(GpsStatus status) {
    if (status == GpsStatus.disabled) {
      return isTr ? 'Konum Servisleri Kapalı' : 'Location Services Disabled';
    } else if (status == GpsStatus.permissionPermanentlyDenied) {
      return isTr ? 'Konum İzni Gerekli' : 'Location Permission Required';
    } else if (status == GpsStatus.permissionDenied) {
      return isTr ? 'Konum Erişimi Gerekli' : 'Location Access Needed';
    }
    return isTr ? 'Konum İzni' : 'Location Permission';
  }

  String permissionMessage(GpsStatus status) {
    if (status == GpsStatus.disabled) {
      return isTr
          ? 'Hızınızı, mesafenizi ve rakımınızı ölçebilmek için lütfen cihaz ayarlarından Konum (GPS) servislerini etkinleştirin.'
          : 'Please enable device location (GPS) services in system settings so SpeedAlt can track speed and altitude.';
    } else if (status == GpsStatus.permissionPermanentlyDenied) {
      return isTr
          ? 'Konum erişimi kalıcı olarak kapatılmış. Hız ve rakım ölçümü için lütfen Uygulama Ayarları üzerinden konum izni verin.'
          : 'Location access is permanently denied. Please grant Location permissions in App Settings.';
    }
    return isTr
        ? 'Hız Ölçer; anlık hız, rakım ve katedilen mesafeyi hesaplamak için cihazınızın GPS verisini kullanır. Konum verileriniz yalnızca cihaz içinde işlenir.'
        : 'SpeedAlt uses your GPS location to calculate speed, altitude and distance. All location data is processed on your device.';
  }

  String permissionButton(GpsStatus status) {
    if (status == GpsStatus.disabled) {
      return isTr ? 'Konum Ayarlarını Aç' : 'Open Location Settings';
    } else if (status == GpsStatus.permissionPermanentlyDenied) {
      return isTr ? 'Uygulama Ayarlarını Aç' : 'Open App Settings';
    }
    return isTr ? 'İzin Ver' : 'Grant Permission';
  }

  // Map Screen
  String get mapSpeed => isTr ? 'HIZ' : 'SPEED';
  String get mapAltitude => isTr ? 'RAKIM' : 'ALTITUDE';
  String get mapDistance => isTr ? 'MESAFE' : 'DISTANCE';
  String get mapMaxSpeed => isTr ? 'MAKS' : 'MAX';
  String get mapDuration => isTr ? 'SÜRE' : 'TIME';
  String get mapSearchingGps => isTr
      ? 'Canlı GPS konumu alınıyor — Konum izni vermek için dokunun'
      : 'Acquiring live GPS location — Tap to grant location permission';
  String get mapEnableGps => isTr ? 'Konumu Aç' : 'Enable GPS';
  String get mapLightTooltip => isTr ? 'Açık Harita' : 'Light Map';
  String get mapDarkTooltip => isTr ? 'Karanlık Harita' : 'Dark Map';
  String get mapZoomIn => isTr ? 'Yakınlaştır' : 'Zoom In';
  String get mapZoomOut => isTr ? 'Uzaklaştır' : 'Zoom Out';
  String get mapFitRoute => isTr ? 'Rotayı Ekrana Sığdır' : 'Fit Route';
  String get mapRecenter => isTr ? 'Konumuma Odaklan' : 'Recenter';

  // History Screen
  String get historyTitle => isTr ? 'Sürüş Geçmişi' : 'Trip History';
  String get historyEmptyTitle => isTr ? 'Henüz Kayıtlı Sürüş Yok' : 'No Recorded Trips Yet';
  String get historyEmptySubtitle => isTr
      ? 'Kokpit ekranından yeni bir sürüş başlatıp bitirdiğinizde tüm rota istatistikleriniz burada saklanır.'
      : 'Start and finish a trip from the Cockpit screen to save your route telemetry and statistics here.';
  String get historyTotalDistance => isTr ? 'Toplam Mesafe' : 'Total Distance';
  String get historyTotalTrips => isTr ? 'Kayıtlı Sürüş' : 'Total Trips';
  String get historyAllTimeMaxSpeed => isTr ? 'Hız Rekoru' : 'Top Speed Record';
  String get historyClearAll => isTr ? 'Geçmişi Temizle' : 'Clear History';
  String get historyClearConfirmTitle => isTr ? 'Tüm geçmiş silinsin mi?' : 'Clear all trip history?';
  String get historyClearConfirmBody => isTr
      ? 'Kaydedilen tüm sürüş kayıtları cihazdan kalıcı olarak silinecek.'
      : 'All saved trip records will be permanently removed from this device.';
  String get historyDelete => isTr ? 'Sil' : 'Delete';
  String get gpsBadge => isTr ? 'GPS Kaydı' : 'GPS Trip';

  // Settings Screen
  String get settingsTitle => isTr ? 'Ayarlar' : 'Settings';
  String get sectionUnits => isTr ? 'ÖLÇÜM BİRİMLERİ' : 'MEASUREMENT UNITS';
  String get speedUnitTitle => isTr ? 'Hız Birimi' : 'Speed Unit';
  String get altitudeUnitTitle => isTr ? 'Rakım Birimi' : 'Altitude Unit';
  String get distanceUnitTitle => isTr ? 'Mesafe Birimi' : 'Distance Unit';
  String get metersLabel => isTr ? 'metre' : 'meters';
  String get feetLabel => isTr ? 'fit' : 'feet';

  String get sectionCockpit => isTr ? 'KOKPİT, HIZ LİMİTİ VE GÖRÜNÜM' : 'COCKPIT, SPEED LIMIT & DISPLAY';
  String get gaugeStyleTitle => isTr ? 'Gösterge Tasarımı' : 'Gauge Style';
  String get speedLimitTitle => isTr ? 'Hız Sınırı Uyarısı' : 'Speed Limit Warning';
  String get speedLimitOff => isTr ? 'Kapalı' : 'Off';
  String get hapticAlertTitle => isTr ? 'Titreşimli Hız Uyarısı' : 'Haptic Speed Alert';
  String get hapticAlertSubtitle => isTr
      ? 'Belirlenen hız sınırı aşıldığında dokunsal uyarı verir'
      : 'Triggers tactile feedback when exceeding the selected speed limit';
  String get themeTitle => isTr ? 'Tema' : 'Theme';
  String get themeSystem => isTr ? 'Sistem' : 'System';
  String get themeLight => isTr ? 'Açık' : 'Light';
  String get themeDark => isTr ? 'Koyu' : 'Dark';
  String get languageTitle => isTr ? 'Uygulama Dili' : 'Language';
  String get keepAwakeTitle => isTr ? 'Ekranı Açık Tut' : 'Keep Screen Awake';
  String get keepAwakeSubtitle => isTr
      ? 'Sürüş takibi aktifken telefon ekranının kapanmasını engeller'
      : 'Prevents phone display from sleeping while tracking is active';

  String get sectionGps => isTr ? 'GPS DOĞRULUĞU & SİNYAL FİLTRESİ' : 'GPS ACCURACY & SIGNAL FILTERING';
  String get gpsSmoothingTitle => isTr ? 'GPS Filtreleme' : 'GPS Smoothing';
  String get gpsSmoothingNormal => isTr ? 'Normal' : 'Normal';
  String get gpsSmoothingHigh => isTr ? 'Yüksek' : 'High';
  String get gpsSmoothingNormalSub => isTr
      ? 'Dengeli tepki süresi ve duraklama sapması önleme'
      : 'Balanced responsiveness and drift prevention';
  String get gpsSmoothingHighSub => isTr
      ? 'Sıkı sinyal filtreleme; otoyol ve yüksek hızlar için ideal'
      : 'Strict filtering, ideal for open highways and high speed';

  // About Screen
  String get aboutSubtitle => isTr
      ? 'Mesafe ve Rakım — Hassas GPS Telemetri & Kokpit'
      : 'Distance & Altitude — Precision GPS Telemetry & Cockpit';
  String get aboutDescription => isTr
      ? 'Cihazınızın GPS alıcısını kullanarak anlık hızınızı, deniz seviyesinden yüksekliğinizi (rakım), toplam tırmanışınızı, pusula yönünüzü ve sürüş rotanızı yüksek doğrulukla ölçün.'
      : 'Measure your real-time speed, altitude above sea level, total ascent, compass heading, and route telemetry using your device\'s GPS receiver.';
  String get aboutFeaturesHeader => isTr ? 'ÖNE ÇIKAN ÖZELLİKLER' : 'KEY CAPABILITIES';
  String get aboutFeature1Title => isTr ? '240° Analog & Dijital Kokpit Kadranı' : '240° Analog & Digital Cockpit Gauge';
  String get aboutFeature1Sub => isTr
      ? 'Dinamik hız bölgeleri, pusula yönü, G-kuvveti ivme göstergesi ve ön cam yansıtma (HUD) modu.'
      : 'Dynamic speed zones, compass bearing, G-force meter, and windshield HUD reflection mode.';
  String get aboutFeature2Title => isTr ? 'Gelişmiş Barometrik/GPS Rakım & Eğim' : 'Advanced GPS Altimeter & Elevation';
  String get aboutFeature2Sub => isTr
      ? 'Anlık rakım, minimum/maksimum irtifa, toplam tırmanış/iniş ve canlı telemetri grafiği.'
      : 'Real-time altitude, min/max elevation, total ascent/descent, and live telemetry chart.';
  String get aboutFeature3Title => isTr ? 'Canlı Rota İzleme & Sürüş Geçmişi' : 'Live Route Tracking & Trip History';
  String get aboutFeature3Sub => isTr
      ? 'Karanlık mod harita üzerinde canlı rota çizimi ve cihaz içi sürüş geçmişi kayıtları.'
      : 'Dark-mode map breadcrumb trail and on-device trip history logs.';

  String get privacyCardTitle => isTr ? 'Cihaz İçi Konum İşleme & Gizlilik' : 'On-Device Location Processing & Privacy';
  String get privacyCardBody => isTr
      ? 'Konum, hız, rakım ve sürüş geçmişi verileriniz tamamen cihazınız üzerinde hesaplanır ve saklanır; hiçbir uzak sunucuya gönderilmez ve hesap açmayı gerektirmez. Uygulamanın ücretsiz sunulabilmesi için yalnızca standart Google AdMob reklam servisi kullanılmaktadır.'
      : 'Your location, speed, altitude, and trip history are calculated and stored strictly on your device and never uploaded to external servers. No user account is required. Google AdMob is used solely to display standard banner and interstitial ads.';

  String get privacyPolicyTitle => isTr ? 'Gizlilik Politikası' : 'Privacy Policy';
  String get privacyPolicyBody => isTr
      ? '1. Konum Verileri:\nHız Ölçer: Mesafe ve Rakım uygulaması, yalnızca uygulama açıkken veya sürüş takibi aktifken anlık hız, irtifa (rakım) ve katedilen mesafeyi hesaplamak amacıyla cihazınızın GPS konum verilerini kullanır. Konum ve rota verileriniz hiçbir sunucumuza aktarılmaz, kaydedilmez veya üçüncü taraflarla paylaşılmaz.\n\n2. Yerel Kayıtlar:\nBirim tercihleriniz ve sürüş geçmişiniz yalnızca cihazınızın yerel hafızasında (SharedPreferences) tutulur; istediğiniz zaman Geçmiş ekranından silebilirsiniz.\n\n3. Reklam Hizmetleri:\nUygulama, ücretsiz erişimi desteklemek amacıyla Google AdMob SDK kullanmaktadır. Google AdMob, işletim sistemi izinlerinize bağlı olarak reklam gösterimi ve performansı için cihaz tanımlayıcılarını işleyebilir.'
      : '1. Location Data:\nSpeedAlt uses your device\'s GPS location data exclusively on your device to compute speed, altitude, and travelled distance. We do not transmit, store on remote servers, or sell your GPS coordinates or route trails.\n\n2. Local Storage:\nYour unit preferences and trip history logs are stored locally on your device and can be deleted at any time.\n\n3. Advertising:\nThe application uses Google AdMob SDK to display advertisements. Depending on your OS privacy settings, Google AdMob may process device identifiers for ad delivery and measurement.';

  String get termsTitle => isTr ? 'Kullanım Koşulları ve Sürüş Güvenliği' : 'Terms of Use & Driving Safety';
  String get termsBody => isTr
      ? '1. Sürüş Güvenliği Uyarısı:\nSürüş esnasında asla telefonu elinize alarak ayar yapmayın. HUD veya araç tutucu kurulumunuzu yola çıkmadan önce tamamlayın. Trafik işaretlerine, yasal hız sınırlarına ve yol koşullarına uymak tamamen sürücünün sorumluluğundadır.\n\n2. Ölçüm Doğruluğu:\nGPS hız ve rakım ölçümleri; uydu görüş açısı, tünel, yüksek binalar, hava koşulları ve cihaz donanımına bağlı olarak sapma gösterebilir. Uygulama verileri bilgilendirme amaçlıdır; aracın resmi hız göstergesinin veya havacılık/denizcilik seyrüsefer cihazlarının yerine geçmez.'
      : '1. Driving Safety Warning:\nNever interact with or adjust the application while driving. Configure your phone mount or HUD mode before starting your vehicle. Always obey official traffic signs and road regulations.\n\n2. Measurement Accuracy:\nGPS speed and altitude readings depend on satellite visibility, terrain, weather, and device hardware. Readings are provided for informational purposes only and do not replace certified vehicle or aviation instruments.';

  String get licensesTitle => isTr ? 'Açık Kaynak Lisansları' : 'Open Source Licenses';
  String get close => isTr ? 'Kapat' : 'Close';

  /// Cardinal direction string from heading degrees (0..360)
  String formatHeadingCardinal(double? heading) {
    if (heading == null || heading.isNaN) return '--';
    final normalized = ((heading % 360) + 360) % 360;
    final dirsTr = ['K', 'KD', 'D', 'GD', 'G', 'GB', 'B', 'KB'];
    final dirsEn = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final idx = ((normalized + 22.5) ~/ 45) % 8;
    final dir = isTr ? dirsTr[idx] : dirsEn[idx];
    return '$dir ${normalized.round()}°';
  }
}
