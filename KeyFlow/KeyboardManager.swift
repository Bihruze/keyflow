import Foundation
import Carbon
import AppKit
import os.log

private let logger = Logger(subsystem: "com.keyflow.app", category: "KeyboardManager")

class KeyboardManager: ObservableObject {
    static let shared = KeyboardManager()

    @Published var isRunning = false
    @Published var mappings: [KeyMapping] = []
    @Published var permissionStatus: String = "Kontrol ediliyor..."

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var hasRequestedPermission = false

    init() {
        loadMappings()
        updatePermissionStatus()
    }

    func updatePermissionStatus() {
        let trusted = AXIsProcessTrusted()
        DispatchQueue.main.async {
            if trusted {
                self.permissionStatus = self.isRunning ? "Aktif" : "İzin var, başlatılıyor..."
            } else {
                self.permissionStatus = "İzin gerekli"
            }
        }
    }

    func start() {
        guard !isRunning else {
            NSLog("[KeyFlow] Zaten çalışıyor, atlanıyor")
            return
        }

        // Accessibility kontrolü - detaylı log
        let trusted = AXIsProcessTrusted()
        NSLog("[KeyFlow] ==========================================")
        NSLog("[KeyFlow] AXIsProcessTrusted: %@", trusted ? "YES" : "NO")
        NSLog("[KeyFlow] Bundle ID: %@", Bundle.main.bundleIdentifier ?? "nil")
        NSLog("[KeyFlow] Executable: %@", Bundle.main.executablePath ?? "nil")
        NSLog("[KeyFlow] hasRequestedPermission: %@", hasRequestedPermission ? "YES" : "NO")
        NSLog("[KeyFlow] ==========================================")

        updatePermissionStatus()

        if !trusted {
            NSLog("[KeyFlow] ❌ Accessibility izni YOK!")
            // Sadece bir kez izin iste
            if !hasRequestedPermission {
                hasRequestedPermission = true
                requestAccessibilityPermission()
            }
            return
        }
        NSLog("[KeyFlow] ✓ Accessibility izni var")

        let eventMask = (1 << CGEventType.keyDown.rawValue) |
                        (1 << CGEventType.keyUp.rawValue) |
                        (1 << CGEventType.flagsChanged.rawValue)

        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { proxy, type, event, refcon in
                return KeyboardManager.shared.handleEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: nil
        ) else {
            NSLog("[KeyFlow] ❌ Event tap oluşturulamadı!")
            DispatchQueue.main.async {
                self.permissionStatus = "Event tap başarısız - Input Monitoring gerekli"
            }
            // Ayarları sadece bir kez aç
            if !hasRequestedPermission {
                hasRequestedPermission = true
                NSLog("[KeyFlow] Input Monitoring ayarları açılıyor...")
                DispatchQueue.main.async {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }
            return
        }

        NSLog("[KeyFlow] ✓ Event tap oluşturuldu")

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)

        // Main RunLoop'a ekle
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        DispatchQueue.main.async {
            self.isRunning = true
            self.permissionStatus = "Aktif - \(self.mappings.count) eşleştirme"
            self.hasRequestedPermission = false // Başarılı oldu, sıfırla
        }
        NSLog("[KeyFlow] ✓ KeyFlow AKTİF - %d eşleştirme yüklendi", self.mappings.count)
    }

    func stop() {
        guard isRunning, let tap = eventTap else { return }

        CGEvent.tapEnable(tap: tap, enable: false)
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }

        eventTap = nil
        runLoopSource = nil
        isRunning = false
        print("[KeyFlow] Durduruldu")
    }

    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        // Tap disable olmuşsa tekrar enable et
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
                NSLog("[KeyFlow] Event tap yeniden etkinleştirildi")
            }
            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown || type == .keyUp else {
            return Unmanaged.passUnretained(event)
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let flags = event.flags

        // Debug log - her tuş basımını göster
        if type == .keyDown {
            NSLog("[KeyFlow] Tuş basıldı: keyCode=%d, flags=%llu", keyCode, flags.rawValue)
        }

        // Thread-safe kopya al
        let currentMappings = mappings

        // Eşleşme kontrol et
        for mapping in currentMappings where mapping.isEnabled {
            if mapping.matches(keyCode: Int(keyCode), flags: flags) {
                NSLog("[KeyFlow] ✓ Eşleşme bulundu: %@", mapping.name)
                if type == .keyDown {
                    return executeAction(mapping: mapping, event: event)
                } else {
                    // Key up için de benzer işlem
                    if case .keyRemap(let newKeyCode, let newFlags) = mapping.action {
                        guard let newEvent = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(newKeyCode), keyDown: false) else {
                            return nil
                        }
                        if let newFlags = newFlags {
                            newEvent.flags = newFlags
                        }
                        return Unmanaged.passRetained(newEvent)
                    }
                }
                return nil // Orijinal eventi engelle
            }
        }

        return Unmanaged.passUnretained(event)
    }

    private func executeAction(mapping: KeyMapping, event: CGEvent) -> Unmanaged<CGEvent>? {
        switch mapping.action {
        case .keyRemap(let newKeyCode, let newFlags):
            guard let newEvent = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(newKeyCode), keyDown: true) else {
                return nil
            }
            if let newFlags = newFlags {
                newEvent.flags = newFlags
            }
            return Unmanaged.passRetained(newEvent)

        case .screenshot:
            DispatchQueue.main.async {
                self.takeScreenshot()
            }
            return nil

        case .openApp(let bundleId):
            DispatchQueue.main.async {
                if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleId) {
                    NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                }
            }
            return nil

        case .runShellCommand(let command):
            DispatchQueue.global(qos: .userInitiated).async {
                let task = Process()
                task.executableURL = URL(fileURLWithPath: "/bin/bash")
                task.arguments = ["-c", command]
                try? task.run()
            }
            return nil

        case .none:
            return nil
        }
    }

    private func takeScreenshot() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-i", "-c"] // Interactive, clipboard'a kopyala
        try? task.run()
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    // MARK: - Persistence

    func saveMappings() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(mappings) {
            UserDefaults.standard.set(data, forKey: "keyMappings")
        }
    }

    func loadMappings() {
        if let data = UserDefaults.standard.data(forKey: "keyMappings") {
            let decoder = JSONDecoder()
            if let loaded = try? decoder.decode([KeyMapping].self, from: data) {
                mappings = loaded
            }
        }

        // Varsayılan eşleştirmeler
        if mappings.isEmpty {
            // Modifier kombinasyonları
            var cmd_shift = CGEventFlags()
            cmd_shift.insert(.maskCommand)
            cmd_shift.insert(.maskShift)

            var cmd_shift_ctrl = CGEventFlags()
            cmd_shift_ctrl.insert(.maskCommand)
            cmd_shift_ctrl.insert(.maskShift)
            cmd_shift_ctrl.insert(.maskControl)

            var cmd_ctrl = CGEventFlags()
            cmd_ctrl.insert(.maskCommand)
            cmd_ctrl.insert(.maskControl)

            var ctrl_shift = CGEventFlags()
            ctrl_shift.insert(.maskControl)
            ctrl_shift.insert(.maskShift)

            mappings = [
                // === F TUŞLARI ===
                KeyMapping(
                    name: "F5 → Hard Refresh",
                    sourceKeyCode: kVK_F5,
                    sourceFlags: CGEventFlagWrapper(CGEventFlags()),
                    action: .keyRemap(kVK_ANSI_R, cmd_shift),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "F11 → Screenshot + Kopyala",
                    sourceKeyCode: kVK_F11,
                    sourceFlags: CGEventFlagWrapper(CGEventFlags()),
                    action: .keyRemap(kVK_ANSI_4, cmd_shift_ctrl),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "F12 → Tam Screenshot + Kopyala",
                    sourceKeyCode: kVK_F12,
                    sourceFlags: CGEventFlagWrapper(CGEventFlags()),
                    action: .keyRemap(kVK_ANSI_3, cmd_shift_ctrl),
                    isEnabled: true
                ),

                // === TEMEL WINDOWS TUŞLARI ===
                KeyMapping(
                    name: "Ctrl+C → Cmd+C (Kopyala)",
                    sourceKeyCode: kVK_ANSI_C,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_C, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+V → Cmd+V (Yapıştır)",
                    sourceKeyCode: kVK_ANSI_V,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_V, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+X → Cmd+X (Kes)",
                    sourceKeyCode: kVK_ANSI_X,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_X, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+Z → Cmd+Z (Geri Al)",
                    sourceKeyCode: kVK_ANSI_Z,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_Z, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+Y → Cmd+Shift+Z (İleri Al)",
                    sourceKeyCode: kVK_ANSI_Y,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_Z, cmd_shift),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+A → Cmd+A (Tümünü Seç)",
                    sourceKeyCode: kVK_ANSI_A,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_A, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+S → Cmd+S (Kaydet)",
                    sourceKeyCode: kVK_ANSI_S,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_S, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+F → Cmd+F (Bul)",
                    sourceKeyCode: kVK_ANSI_F,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_F, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+N → Cmd+N (Yeni)",
                    sourceKeyCode: kVK_ANSI_N,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_N, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+O → Cmd+O (Aç)",
                    sourceKeyCode: kVK_ANSI_O,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_O, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+P → Cmd+P (Yazdır)",
                    sourceKeyCode: kVK_ANSI_P,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_P, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+W → Cmd+W (Kapat)",
                    sourceKeyCode: kVK_ANSI_W,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_W, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+T → Cmd+T (Yeni Sekme)",
                    sourceKeyCode: kVK_ANSI_T,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_T, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+L → Cmd+L (Adres Çubuğu)",
                    sourceKeyCode: kVK_ANSI_L,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_L, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+R → Cmd+R (Yenile)",
                    sourceKeyCode: kVK_ANSI_R,
                    sourceFlags: CGEventFlagWrapper(.maskControl),
                    action: .keyRemap(kVK_ANSI_R, .maskCommand),
                    isEnabled: true
                ),

                // === ZOR KOMBİNASYONLAR ===
                KeyMapping(
                    name: "Ctrl+Shift+T → Kapalı Sekmeyi Aç",
                    sourceKeyCode: kVK_ANSI_T,
                    sourceFlags: CGEventFlagWrapper(ctrl_shift),
                    action: .keyRemap(kVK_ANSI_T, cmd_shift),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+Shift+N → Gizli Pencere",
                    sourceKeyCode: kVK_ANSI_N,
                    sourceFlags: CGEventFlagWrapper(ctrl_shift),
                    action: .keyRemap(kVK_ANSI_N, cmd_shift),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+Shift+P → Gizli Pencere (Firefox)",
                    sourceKeyCode: kVK_ANSI_P,
                    sourceFlags: CGEventFlagWrapper(ctrl_shift),
                    action: .keyRemap(kVK_ANSI_P, cmd_shift),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Alt+F4 → Cmd+Q (Uygulamayı Kapat)",
                    sourceKeyCode: kVK_F4,
                    sourceFlags: CGEventFlagWrapper(.maskAlternate),
                    action: .keyRemap(kVK_ANSI_Q, .maskCommand),
                    isEnabled: true
                ),
                KeyMapping(
                    name: "Ctrl+Shift+Esc → Activity Monitor",
                    sourceKeyCode: kVK_Escape,
                    sourceFlags: CGEventFlagWrapper(ctrl_shift),
                    action: .openApp("com.apple.ActivityMonitor"),
                    isEnabled: true
                )
            ]
            saveMappings()
        }
    }

    func addMapping(_ mapping: KeyMapping) {
        mappings.append(mapping)
        saveMappings()
    }

    func removeMapping(at index: Int) {
        mappings.remove(at: index)
        saveMappings()
    }

    func toggleMapping(at index: Int) {
        mappings[index].isEnabled.toggle()
        saveMappings()
    }
}
