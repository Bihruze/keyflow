import SwiftUI
import Carbon
import os.log

private let appLogger = Logger(subsystem: "com.keyflow.app", category: "App")

@main
struct KeyFlowApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            MainWindowView()
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 800, height: 600)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var keyboardManager: KeyboardManager!

    func applicationDidFinishLaunching(_ notification: Notification) {
        appLogger.info("=== KeyFlow Starting ===")
        NSLog("[KeyFlow] App starting...")

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard.fill", accessibilityDescription: "KeyFlow")
            button.action = #selector(statusBarClicked)
            button.target = self
        }

        keyboardManager = KeyboardManager.shared

        let trusted = AXIsProcessTrusted()
        NSLog("[KeyFlow] Initial AXIsProcessTrusted: %@", trusted ? "YES" : "NO")

        // Her durumda start() çağır - içeride kontrol var
        keyboardManager.start()
    }

    @objc func statusBarClicked() {
        NSApp.activate(ignoringOtherApps: true)
        if let window = NSApp.windows.first {
            window.makeKeyAndOrderFront(nil)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}

// MARK: - Ana Pencere
struct MainWindowView: View {
    @ObservedObject var km = KeyboardManager.shared
    @ObservedObject var loc = Localization.shared
    @State private var showingAddSheet = false
    @State private var selectedCategory = "all"
    @State private var searchText = ""
    @State private var hasPermission = AXIsProcessTrusted()

    let permissionTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var categories: [(String, String, String)] {
        [
            ("all", loc.all, "square.grid.2x2"),
            ("fkeys", loc.fKeys, "keyboard"),
            ("basic", loc.basic, "doc.on.doc"),
            ("advanced", loc.advanced, "gearshape.2"),
            ("custom", loc.custom, "star")
        ]
    }

    var filteredMappings: [KeyMapping] {
        km.mappings.filter { mapping in
            let matchesSearch = searchText.isEmpty || mapping.name.localizedCaseInsensitiveContains(searchText)
            let matchesCategory: Bool
            switch selectedCategory {
            case "fkeys": matchesCategory = mapping.name.contains("F5") || mapping.name.contains("F11") || mapping.name.contains("F12") || mapping.name.contains("F4")
            case "basic": matchesCategory = mapping.name.contains("Ctrl+C") || mapping.name.contains("Ctrl+V") || mapping.name.contains("Ctrl+X") || mapping.name.contains("Ctrl+Z") || mapping.name.contains("Ctrl+A") || mapping.name.contains("Ctrl+S")
            case "advanced": matchesCategory = mapping.name.contains("Shift") || mapping.name.contains("Alt")
            case "custom": matchesCategory = false // Kullanıcı ekledikleri
            default: matchesCategory = true
            }
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {
        ZStack {
            // Arka plan gradient
            LinearGradient(
                colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Ana içerik
                HStack(spacing: 0) {
                    // Sol sidebar
                    sidebarView

                    // Sağ içerik
                    contentView
                }
            }
        }
        .frame(minWidth: 800, minHeight: 600)
        .sheet(isPresented: $showingAddSheet) {
            AddMappingSheet(isPresented: $showingAddSheet)
        }
        .onReceive(permissionTimer) { _ in
            let newPermission = AXIsProcessTrusted()
            hasPermission = newPermission
            km.updatePermissionStatus()

            // Sadece izin varsa ve çalışmıyorsa başlat
            if newPermission && !km.isRunning {
                km.start()
            }
        }
    }

    // MARK: - Header
    var headerView: some View {
        HStack(spacing: 16) {
            // Logo ve başlık
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LinearGradient(colors: [Color(hex: "667eea"), Color(hex: "764ba2")], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 44, height: 44)
                    Image(systemName: "keyboard.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(loc.appTitle)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    Text(loc.appSubtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
            }

            Spacer()

            // Dil seçici
            Picker("", selection: $loc.current) {
                ForEach(Language.allCases, id: \.self) { lang in
                    Text(lang.displayName).tag(lang)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 100)

            // Arama
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.5))
                TextField(loc.search, text: $searchText)
                    .textFieldStyle(.plain)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
            .frame(width: 200)

            // Durum badge
            HStack(spacing: 8) {
                Circle()
                    .fill(km.isRunning ? Color.green : Color.red)
                    .frame(width: 10, height: 10)
                    .shadow(color: km.isRunning ? .green.opacity(0.5) : .red.opacity(0.5), radius: 4)
                Text(km.isRunning ? loc.active : loc.inactive)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(km.isRunning ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
            .cornerRadius(20)

            // Ayarlar
            Button(action: {}) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(Color.black.opacity(0.2))
    }

    // MARK: - Sidebar
    var sidebarView: some View {
        VStack(spacing: 8) {
            // Kontrol kartı
            VStack(spacing: 16) {
                HStack {
                    Text(loc.control)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                        .textCase(.uppercase)
                    Spacer()
                }

                Toggle(isOn: Binding(
                    get: { km.isRunning },
                    set: { newValue in
                        if newValue { km.start() } else { km.stop() }
                    }
                )) {
                    HStack {
                        Image(systemName: "power")
                            .foregroundColor(km.isRunning ? .green : .white.opacity(0.5))
                        Text(km.isRunning ? loc.running : loc.stopped)
                            .foregroundColor(.white)
                    }
                }
                .toggleStyle(.switch)
                .tint(.green)
            }
            .padding(16)
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)

            // Kategoriler
            VStack(spacing: 8) {
                HStack {
                    Text(loc.categories)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                        .textCase(.uppercase)
                    Spacer()
                }
                .padding(.horizontal, 4)

                ForEach(categories, id: \.0) { cat in
                    CategoryButton(
                        icon: cat.2,
                        title: cat.1,
                        isSelected: selectedCategory == cat.0,
                        count: countForCategory(cat.0)
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCategory = cat.0
                        }
                    }
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)

            // İstatistikler
            VStack(spacing: 12) {
                HStack {
                    Text(loc.statistics)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                        .textCase(.uppercase)
                    Spacer()
                }

                StatRow(label: loc.total, value: "\(km.mappings.count)", color: .blue)
                StatRow(label: loc.enabled, value: "\(km.mappings.filter { $0.isEnabled }.count)", color: .green)
                StatRow(label: loc.disabled, value: "\(km.mappings.filter { !$0.isEnabled }.count)", color: .orange)
            }
            .padding(16)
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)

            Spacer()

            // Durum göstergesi
            VStack(spacing: 8) {
                // Durum metni
                Text(km.permissionStatus)
                    .font(.system(size: 11))
                    .foregroundColor(km.isRunning ? .green : .orange)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(km.isRunning ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
                    .cornerRadius(6)

                // İzin butonu - sadece çalışmıyorsa göster
                if !km.isRunning {
                    Button(action: {
                        // Her iki ayarı da aç
                        if let url1 = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                            NSWorkspace.shared.open(url1)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            if let url2 = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
                                NSWorkspace.shared.open(url2)
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "gear")
                            Text(loc.openSettings)
                                .font(.system(size: 11))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(width: 220)
        .background(Color.black.opacity(0.1))
    }

    // MARK: - Content
    var contentView: some View {
        VStack(spacing: 0) {
            // Üst bar
            HStack {
                Text(loc.keyMappings)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                Button(action: { showingAddSheet = true }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text(loc.addNew)
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(LinearGradient(colors: [Color(hex: "667eea"), Color(hex: "764ba2")], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
            .padding(20)

            // Liste
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(Array(filteredMappings.enumerated()), id: \.element.id) { index, mapping in
                        MappingCard(mapping: mapping) {
                            if let idx = km.mappings.firstIndex(where: { $0.id == mapping.id }) {
                                km.toggleMapping(at: idx)
                            }
                        } onDelete: {
                            if let idx = km.mappings.firstIndex(where: { $0.id == mapping.id }) {
                                withAnimation { km.removeMapping(at: idx) }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
    }

    func countForCategory(_ cat: String) -> Int {
        switch cat {
        case "fkeys": return km.mappings.filter { $0.name.contains("F5") || $0.name.contains("F11") || $0.name.contains("F12") || $0.name.contains("F4") }.count
        case "basic": return km.mappings.filter { $0.name.contains("Ctrl+C") || $0.name.contains("Ctrl+V") || $0.name.contains("Ctrl+X") || $0.name.contains("Ctrl+Z") || $0.name.contains("Ctrl+A") || $0.name.contains("Ctrl+S") }.count
        case "advanced": return km.mappings.filter { $0.name.contains("Shift") || $0.name.contains("Alt") }.count
        case "custom": return 0
        default: return km.mappings.count
        }
    }
}

// MARK: - Components
struct CategoryButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.6))
                    .frame(width: 20)
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                Spacer()
                Text("\(count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isSelected ? Color.white.opacity(0.15) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct StatRow: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

struct MappingCard: View {
    let mapping: KeyMapping
    let onToggle: () -> Void
    let onDelete: () -> Void
    @ObservedObject var loc = Localization.shared

    var body: some View {
        HStack(spacing: 16) {
            // Kaynak
            VStack(spacing: 4) {
                Text(sourceText)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(hex: "3b82f6").opacity(0.3))
                    .cornerRadius(8)
                Text(loc.source)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.4))
            }

            // Ok
            Image(systemName: "arrow.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.3))

            // Hedef
            VStack(spacing: 4) {
                Text(targetText)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(hex: "22c55e").opacity(0.3))
                    .cornerRadius(8)
                Text(loc.target)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.4))
            }

            Spacer()

            // İsim
            Text(mapping.name)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
                .lineLimit(1)
                .frame(maxWidth: 150, alignment: .trailing)

            // Toggle
            Toggle("", isOn: Binding(get: { mapping.isEnabled }, set: { _ in onToggle() }))
                .toggleStyle(.switch)
                .tint(.green)
                .scaleEffect(0.8)

            // Sil
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 12))
                    .foregroundColor(.red.opacity(0.7))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(Color.white.opacity(mapping.isEnabled ? 0.08 : 0.03))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }

    var sourceText: String {
        KeyCodeHelper.fullDescription(keyCode: mapping.sourceKeyCode, flags: mapping.sourceFlags.flags)
    }

    var targetText: String {
        switch mapping.action {
        case .keyRemap(let kc, let f): return KeyCodeHelper.fullDescription(keyCode: kc, flags: f ?? [])
        case .screenshot: return "Screenshot"
        case .openApp(let b): return b.components(separatedBy: ".").last ?? "App"
        case .runShellCommand: return "Shell"
        case .none: return "Block"
        }
    }
}

// MARK: - Add Sheet
struct AddMappingSheet: View {
    @Binding var isPresented: Bool
    @ObservedObject var km = KeyboardManager.shared
    @ObservedObject var loc = Localization.shared
    @State private var name = ""
    @State private var sourceKey = kVK_F5
    @State private var srcCtrl = false
    @State private var srcShift = false
    @State private var srcOpt = false
    @State private var srcCmd = false
    @State private var actionType = 0
    @State private var targetKey = kVK_ANSI_R
    @State private var tgtCtrl = false
    @State private var tgtShift = true
    @State private var tgtOpt = false
    @State private var tgtCmd = true
    @State private var bundleId = "com.apple.Safari"
    @State private var shellCmd = ""

    let keys: [(Int, String)] = [
        (kVK_ANSI_A, "A"), (kVK_ANSI_B, "B"), (kVK_ANSI_C, "C"), (kVK_ANSI_D, "D"), (kVK_ANSI_E, "E"),
        (kVK_ANSI_F, "F"), (kVK_ANSI_G, "G"), (kVK_ANSI_H, "H"), (kVK_ANSI_I, "I"), (kVK_ANSI_J, "J"),
        (kVK_ANSI_K, "K"), (kVK_ANSI_L, "L"), (kVK_ANSI_M, "M"), (kVK_ANSI_N, "N"), (kVK_ANSI_O, "O"),
        (kVK_ANSI_P, "P"), (kVK_ANSI_Q, "Q"), (kVK_ANSI_R, "R"), (kVK_ANSI_S, "S"), (kVK_ANSI_T, "T"),
        (kVK_ANSI_U, "U"), (kVK_ANSI_V, "V"), (kVK_ANSI_W, "W"), (kVK_ANSI_X, "X"), (kVK_ANSI_Y, "Y"),
        (kVK_ANSI_Z, "Z"), (kVK_ANSI_0, "0"), (kVK_ANSI_1, "1"), (kVK_ANSI_2, "2"), (kVK_ANSI_3, "3"),
        (kVK_ANSI_4, "4"), (kVK_ANSI_5, "5"), (kVK_ANSI_6, "6"), (kVK_ANSI_7, "7"), (kVK_ANSI_8, "8"),
        (kVK_ANSI_9, "9"), (kVK_F1, "F1"), (kVK_F2, "F2"), (kVK_F3, "F3"), (kVK_F4, "F4"), (kVK_F5, "F5"),
        (kVK_F6, "F6"), (kVK_F7, "F7"), (kVK_F8, "F8"), (kVK_F9, "F9"), (kVK_F10, "F10"), (kVK_F11, "F11"),
        (kVK_F12, "F12"), (kVK_Return, "Enter"), (kVK_Tab, "Tab"), (kVK_Space, "Space"), (kVK_Escape, "Esc")
    ]

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Text(loc.newMapping)
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }

            // İsim
            VStack(alignment: .leading, spacing: 8) {
                Text(loc.name).font(.headline)
                TextField(loc.nameExample, text: $name)
                    .textFieldStyle(.roundedBorder)
            }

            // Kaynak
            GroupBox(loc.sourceKey) {
                VStack(spacing: 12) {
                    Picker(loc.key, selection: $sourceKey) {
                        ForEach(keys, id: \.0) { Text($0.1).tag($0.0) }
                    }
                    HStack {
                        Toggle("Ctrl", isOn: $srcCtrl)
                        Toggle("Shift", isOn: $srcShift)
                        Toggle("Option", isOn: $srcOpt)
                        Toggle("Cmd", isOn: $srcCmd)
                    }
                }
                .padding(8)
            }

            // Aksiyon
            GroupBox(loc.action) {
                VStack(spacing: 12) {
                    Picker("", selection: $actionType) {
                        Text(loc.key).tag(0)
                        Text(loc.screenshot).tag(1)
                        Text(loc.application).tag(2)
                        Text(loc.shell).tag(3)
                    }
                    .pickerStyle(.segmented)

                    if actionType == 0 {
                        Picker(loc.target, selection: $targetKey) {
                            ForEach(keys, id: \.0) { Text($0.1).tag($0.0) }
                        }
                        HStack {
                            Toggle("Ctrl", isOn: $tgtCtrl)
                            Toggle("Shift", isOn: $tgtShift)
                            Toggle("Option", isOn: $tgtOpt)
                            Toggle("Cmd", isOn: $tgtCmd)
                        }
                    } else if actionType == 2 {
                        TextField("Bundle ID", text: $bundleId).textFieldStyle(.roundedBorder)
                    } else if actionType == 3 {
                        TextField(loc.shell, text: $shellCmd).textFieldStyle(.roundedBorder)
                    }
                }
                .padding(8)
            }

            Spacer()

            // Butonlar
            HStack {
                Button(loc.cancel) { isPresented = false }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button(loc.add) { addMapping(); isPresented = false }
                    .buttonStyle(.borderedProminent)
                    .disabled(name.isEmpty)
            }
        }
        .padding(24)
        .frame(width: 500, height: 520)
    }

    func addMapping() {
        var sf = CGEventFlags()
        if srcCtrl { sf.insert(.maskControl) }
        if srcShift { sf.insert(.maskShift) }
        if srcOpt { sf.insert(.maskAlternate) }
        if srcCmd { sf.insert(.maskCommand) }

        let action: KeyAction
        switch actionType {
        case 0:
            var tf = CGEventFlags()
            if tgtCtrl { tf.insert(.maskControl) }
            if tgtShift { tf.insert(.maskShift) }
            if tgtOpt { tf.insert(.maskAlternate) }
            if tgtCmd { tf.insert(.maskCommand) }
            action = .keyRemap(targetKey, tf)
        case 1: action = .screenshot
        case 2: action = .openApp(bundleId)
        case 3: action = .runShellCommand(shellCmd)
        default: action = .none
        }

        km.addMapping(KeyMapping(name: name, sourceKeyCode: sourceKey, sourceFlags: CGEventFlagWrapper(sf), action: action, isEnabled: true))
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
