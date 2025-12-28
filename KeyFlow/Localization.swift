import Foundation

enum Language: String, CaseIterable, Codable {
    case english = "en"
    case turkish = "tr"

    var displayName: String {
        switch self {
        case .english: return "English"
        case .turkish: return "Türkçe"
        }
    }
}

class Localization: ObservableObject {
    static let shared = Localization()

    @Published var current: Language {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: "appLanguage")
        }
    }

    init() {
        if let saved = UserDefaults.standard.string(forKey: "appLanguage"),
           let lang = Language(rawValue: saved) {
            current = lang
        } else {
            // Sistem diline göre varsayılan
            let systemLang = Locale.current.language.languageCode?.identifier ?? "en"
            current = systemLang == "tr" ? .turkish : .english
        }
    }

    // MARK: - Localized Strings

    var appTitle: String {
        current == .turkish ? "KeyFlow" : "KeyFlow"
    }

    var appSubtitle: String {
        current == .turkish ? "Profesyonel Klavye Yöneticisi" : "Professional Keyboard Manager"
    }

    var search: String {
        current == .turkish ? "Ara..." : "Search..."
    }

    var active: String {
        current == .turkish ? "Aktif" : "Active"
    }

    var inactive: String {
        current == .turkish ? "Devre Dışı" : "Inactive"
    }

    var control: String {
        current == .turkish ? "Kontrol" : "Control"
    }

    var running: String {
        current == .turkish ? "Çalışıyor" : "Running"
    }

    var stopped: String {
        current == .turkish ? "Durduruldu" : "Stopped"
    }

    var categories: String {
        current == .turkish ? "Kategoriler" : "Categories"
    }

    var all: String {
        current == .turkish ? "Tümü" : "All"
    }

    var fKeys: String {
        current == .turkish ? "F Tuşları" : "F Keys"
    }

    var basic: String {
        current == .turkish ? "Temel" : "Basic"
    }

    var advanced: String {
        current == .turkish ? "Gelişmiş" : "Advanced"
    }

    var custom: String {
        current == .turkish ? "Özel" : "Custom"
    }

    var statistics: String {
        current == .turkish ? "İstatistikler" : "Statistics"
    }

    var total: String {
        current == .turkish ? "Toplam" : "Total"
    }

    var enabled: String {
        current == .turkish ? "Aktif" : "Enabled"
    }

    var disabled: String {
        current == .turkish ? "Devre Dışı" : "Disabled"
    }

    var keyMappings: String {
        current == .turkish ? "Tuş Eşleştirmeleri" : "Key Mappings"
    }

    var addNew: String {
        current == .turkish ? "Yeni Ekle" : "Add New"
    }

    var source: String {
        current == .turkish ? "Kaynak" : "Source"
    }

    var target: String {
        current == .turkish ? "Hedef" : "Target"
    }

    var permissionRequired: String {
        current == .turkish ? "İzin gerekli" : "Permission required"
    }

    var permissionGranted: String {
        current == .turkish ? "İzin var, başlatılıyor..." : "Permission granted, starting..."
    }

    var eventTapFailed: String {
        current == .turkish ? "Event tap başarısız - Input Monitoring gerekli" : "Event tap failed - Input Monitoring required"
    }

    func activeWithCount(_ count: Int) -> String {
        current == .turkish ? "Aktif - \(count) eşleştirme" : "Active - \(count) mappings"
    }

    var openSettings: String {
        current == .turkish ? "Ayarları Aç" : "Open Settings"
    }

    var language: String {
        current == .turkish ? "Dil" : "Language"
    }

    var newMapping: String {
        current == .turkish ? "Yeni Eşleştirme" : "New Mapping"
    }

    var name: String {
        current == .turkish ? "İsim" : "Name"
    }

    var sourceKey: String {
        current == .turkish ? "Kaynak Tuş" : "Source Key"
    }

    var action: String {
        current == .turkish ? "Aksiyon" : "Action"
    }

    var key: String {
        current == .turkish ? "Tuş" : "Key"
    }

    var screenshot: String {
        current == .turkish ? "Ekran Görüntüsü" : "Screenshot"
    }

    var application: String {
        current == .turkish ? "Uygulama" : "Application"
    }

    var shell: String {
        current == .turkish ? "Kabuk Komutu" : "Shell Command"
    }

    var cancel: String {
        current == .turkish ? "İptal" : "Cancel"
    }

    var add: String {
        current == .turkish ? "Ekle" : "Add"
    }

    var nameExample: String {
        current == .turkish ? "Örn: F5 ile Refresh" : "Ex: F5 for Refresh"
    }
}
