import SwiftUI
import UIKit
import WebKit
import PhotosUI

enum WorkPhase: String, CaseIterable, Identifiable {
    case sebelumCuci = "Mau Cuci"
    case setelahCuci = "Setelah Cuci"
    var id: String { rawValue }
}

@main
struct SIPGNApp: App {
    var body: some Scene {
        WindowGroup {
            MainWebContainer()
                .ignoresSafeArea(.edges, edges: .bottom)
        }
    }
}

struct MainWebContainer: View {
    @State private var activePhase: WorkPhase = .sebelumCuci
    @State private var pickerTargetPhase: WorkPhase? = nil

    @State private var fotoMauCuci: [String] = []
    @State private var fotoSetelahCuci: [String] = []
    @State private var photoRotationIndex: Int = 0

    @State private var triggerSmartFill = false
    @State private var triggerClickSelesai = false
    @State private var triggerAutoLogin = false
    @State private var reloadTrigger = false

    @State private var showCredentialAlert = false
    @State private var showQuickBar = true
    @State private var statusBanner: String = ""

    @AppStorage("saved_username") private var savedUser: String = ""
    @AppStorage("saved_password") private var savedPass: String = ""

    var currentPhotoPool: [String] {
        activePhase == .sebelumCuci ? fotoMauCuci : fotoSetelahCuci
    }

    var selectedPhotoBase64: String {
        guard !currentPhotoPool.isEmpty else { return "" }
        return currentPhotoPool[photoRotationIndex % currentPhotoPool.count]
    }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                SIPGNWebView(
                    url: URL(string: "https://pop-sipgn.bgn.go.id/")!,
                    reloadTrigger: $reloadTrigger,
                    triggerAutoLogin: $triggerAutoLogin,
                    triggerSmartFill: $triggerSmartFill,
                    triggerClickSelesai: $triggerClickSelesai,
                    username: savedUser,
                    password: savedPass,
                    photoBase64: selectedPhotoBase64,
                    onStatus: { msg in
                        showBanner(msg)
                    }
                )

                if showQuickBar {
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Picker("Tahap", selection: $activePhase) {
                                ForEach(WorkPhase.allCases) { phase in
                                    Text(phase.rawValue).tag(phase)
                                }
                            }
                            .pickerStyle(.segmented)

                            Button {
                                pickerTargetPhase = activePhase
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "photo.stack.fill")
                                    Text("\(currentPhotoPool.count)/4 Foto")
                                }
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(currentPhotoPool.isEmpty ? .red : .primary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color(.systemGray5))
                                .cornerRadius(8)
                            }
                        }

                        HStack(spacing: 8) {
                            Button {
                                if currentPhotoPool.isEmpty {
                                    showBanner("Pilih dulu 4 foto '\(activePhase.rawValue)'!")
                                    pickerTargetPhase = activePhase
                                } else {
                                    triggerSmartFill = true
                                    photoRotationIndex += 1
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "bolt.fill")
                                    Text("Isi Porsi + Foto #\(currentPhotoPool.isEmpty ? 0 : ((photoRotationIndex % currentPhotoPool.count) + 1))")
                                }
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(activePhase == .sebelumCuci ? Color.orange : Color.blue)
                                .cornerRadius(10)
                            }

                            Button {
                                triggerClickSelesai = true
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Selesai")
                                }
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 11)
                                .background(Color.green)
                                .cornerRadius(10)
                            }

                            Menu {
                                Button {
                                    pickerTargetPhase = .sebelumCuci
                                } label: {
                                    Label("Set 4 Foto: Mau Cuci (\(fotoMauCuci.count)/4)", systemImage: "tray.and.arrow.down")
                                }
                                Button {
                                    pickerTargetPhase = .setelahCuci
                                } label: {
                                    Label("Set 4 Foto: Setelah Cuci (\(fotoSetelahCuci.count)/4)", systemImage: "sparkles")
                                }
                                Divider()
                                Button {
                                    triggerAutoLogin = true
                                } label: {
                                    Label("Auto-Isi Login", systemImage: "person.fill.checkmark")
                                }
                                Button {
                                    showCredentialAlert = true
                                } label: {
                                    Label("Atur Akun Login", systemImage: "key.fill")
                                }
                                Button {
                                    reloadTrigger = true
                                } label: {
                                    Label("Refresh Halaman", systemImage: "arrow.clockwise")
                                }
                                Button {
                                    showQuickBar = false
                                } label: {
                                    Label("Sembunyikan Bar", systemImage: "eye.slash")
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 22)
                    .background(Color(.systemBackground))
                    .overlay(Divider(), alignment: .top)
                }
            }

            if !showQuickBar {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showQuickBar = true
                        } label: {
                            Image(systemName: "bolt.circle.fill")
                                .font(.system(size: 38))
                                .foregroundStyle(.white, .blue)
                                .padding(16)
                        }
                    }
                }
            }

            if !statusBanner.isEmpty {
                Text(statusBanner)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.85))
                    .cornerRadius(20)
                    .padding(.top, 54)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            loadSavedPhotos()
        }
        .sheet(item: $pickerTargetPhase) { targetPhase in
            MultiPhotoPicker(maxSelection: 4) { images in
                guard !images.isEmpty else { return }
                let encodedList = images.compactMap { img -> String? in
                    let resized = resizeImage(image: img, maxDimension: 1200)
                    return resized.jpegData(compressionQuality: 0.65)?.base64EncodedString()
                }
                if targetPhase == .sebelumCuci {
                    fotoMauCuci = encodedList
                    savePhotoPool(encodedList, key: "pool_mau_cuci")
                } else {
                    fotoSetelahCuci = encodedList
                    savePhotoPool(encodedList, key: "pool_setelah_cuci")
                }
                showBanner("\(encodedList.count) foto '\(targetPhase.rawValue)' tersimpan!")
            }
        }
        .alert("Simpan Akun Auto-Login", isPresented: $showCredentialAlert) {
            TextField("Username / NIK", text: $savedUser)
                .textInputAutocapitalization(.never)
            SecureField("Password", text: $savedPass)
            Button("Simpan", role: .none) {}
            Button("Batal", role: .cancel) {}
        }
    }

    private func showBanner(_ text: String) {
        withAnimation { statusBanner = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            if statusBanner == text {
                withAnimation { statusBanner = "" }
            }
        }
    }

    private func resizeImage(image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let ratio = max(size.width, size.height) / maxDimension
        if ratio <= 1.0 { return image }
        let newSize = CGSize(width: size.width / ratio, height: size.height / ratio)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    private func savePhotoPool(_ pool: [String], key: String) {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("\(key).json")
        if let data = try? JSONEncoder().encode(pool) {
            try? data.write(to: url)
        }
    }

    private func loadSavedPhotos() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        if let data1 = try? Data(contentsOf: dir.appendingPathComponent("pool_mau_cuci.json")),
           let list1 = try? JSONDecoder().decode([String].self, from: data1) {
            fotoMauCuci = list1
        }
        if let data2 = try? Data(contentsOf: dir.appendingPathComponent("pool_setelah_cuci.json")),
           let list2 = try? JSONDecoder().decode([String].self, from: data2) {
            fotoSetelahCuci = list2
        }
    }
}

struct MultiPhotoPicker: UIViewControllerRepresentable {
    let maxSelection: Int
    let onPick: ([UIImage]) -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = maxSelection
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let onPick: ([UIImage]) -> Void
        init(onPick: @escaping ([UIImage]) -> Void) { self.onPick = onPick }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard !results.isEmpty else { return }

            var loadedImages: [UIImage] = []
            let group = DispatchGroup()

            for result in results {
                if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                    group.enter()
                    result.itemProvider.loadObject(ofClass: UIImage.self) { image, _ in
                        if let img = image as? UIImage {
                            loadedImages.append(img)
                        }
                        group.leave()
                    }
                }
            }

            group.notify(queue: .main) {
                self.onPick(loadedImages)
            }
        }
    }
}

struct SIPGNWebView: UIViewControllerRepresentable {
    let url: URL
    @Binding var reloadTrigger: Bool
    @Binding var triggerAutoLogin: Bool
    @Binding var triggerSmartFill: Bool
    @Binding var triggerClickSelesai: Bool

    let username: String
    let password: String
    let photoBase64: String
    let onStatus: (String) -> Void

    func makeUIViewController(context: Context) -> SIPGNViewController {
        return SIPGNViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SIPGNViewController, context: Context) {
        if reloadTrigger {
            uiViewController.reloadPage()
            DispatchQueue.main.async { reloadTrigger = false }
        }
        if triggerAutoLogin {
            uiViewController.runAutoLogin(username: username, password: password, onStatus: onStatus)
            DispatchQueue.main.async { triggerAutoLogin = false }
        }
        if triggerSmartFill {
            uiViewController.smartFillPortionsAndPhoto(photoBase64: photoBase64, onStatus: onStatus)
            DispatchQueue.main.async { triggerSmartFill = false }
        }
        if triggerClickSelesai {
            uiViewController.clickSelesaiButton(onStatus: onStatus)
            DispatchQueue.main.async { triggerClickSelesai = false }
        }
    }
}

class SIPGNViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private let targetURL: URL

    init(url: URL) {
        self.targetURL = url
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let config = WKWebViewConfiguration()
        config.websiteDataStore = WKWebsiteDataStore.default()
        config.allowsInlineMediaPlayback = true

        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        config.defaultWebpagePreferences = prefs

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.backgroundColor = .white
        webView.isOpaque = true
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1"

        view.addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        webView.load(URLRequest(url: targetURL))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        webView.setNeedsLayout()
        webView.layoutIfNeeded()
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.webView.reload()
        }
    }

    func reloadPage() {
        webView.reload()
    }

    func runAutoLogin(username: String, password: String, onStatus: @escaping (String) -> Void) {
        let safeUser = username.replacingOccurrences(of: "'", with: "\\'")
        let safePass = password.replacingOccurrences(of: "'", with: "\\'")

        let js = """
        (function() {
            function setVal(el, val) {
                if (!el) return;
                const last = el.value;
                el.value = val;
                if (el._valueTracker) el._valueTracker.setValue(last);
                el.dispatchEvent(new Event('input', { bubbles: true }));
                el.dispatchEvent(new Event('change', { bubbles: true }));
            }
            const passInput = document.querySelector('input[type="password"]');
            if (passInput && '\(safeUser)' !== '') {
                const userInput = document.querySelector('input[type="text"], input[type="email"], input[name*="user"], input[name*="nik"]');
                setVal(userInput, '\(safeUser)');
                setVal(passInput, '\(safePass)');
                return 'Login terisi otomatis!';
            }
            return 'Kolom login tidak ditemukan';
        })();
        """
        webView.evaluateJavaScript(js) { res, _ in
            if let msg = res as? String { DispatchQueue.main.async { onStatus(msg) } }
        }
    }

    func smartFillPortionsAndPhoto(photoBase64: String, onStatus: @escaping (String) -> Void) {
        let js = """
        (function() {
            let logs = [];

            function setVal(el, val) {
                if (!el) return;
                const last = el.value;
                el.value = val;
                if (el._valueTracker) el._valueTracker.setValue(last);
                el.dispatchEvent(new Event('input', { bubbles: true }));
                el.dispatchEvent(new Event('change', { bubbles: true }));
            }

            const bodyText = document.body.innerText || '';
            const besarMatch = bodyText.match(/Porsi\\s*Besar\\s*[:\\n\\r\\t]*\\s*(\\d+)/i);
            const kecilMatch = bodyText.match(/Porsi\\s*Kecil\\s*[:\\n\\r\\t]*\\s*(\\d+)/i);
            const totalMatch = bodyText.match(/(\\d+)\\s*porsi\\s*total/i) || bodyText.match(/Total\\s*Porsi\\s*[:\\n\\r\\t]*\\s*(\\d+)/i);

            const valBesar = besarMatch ? besarMatch[1] : null;
            const valKecil = kecilMatch ? kecilMatch[1] : null;
            const valTotal = totalMatch ? totalMatch[1] : null;

            const visibleInputs = Array.from(document.querySelectorAll('input[type="number"], input[type="text"], input[type="tel"]'))
                .filter(i => i.offsetParent !== null && !i.readOnly && !i.disabled && i.type !== 'password');

            if (valBesar !== null && valKecil !== null && visibleInputs.length >= 2) {
                let inputBesar = visibleInputs.find(i => ((i.name || '') + (i.id || '') + (i.placeholder || '')).toLowerCase().includes('besar')) || visibleInputs[0];
                let inputKecil = visibleInputs.find(i => ((i.name || '') + (i.id || '') + (i.placeholder || '')).toLowerCase().includes('kecil')) || visibleInputs[1];

                setVal(inputBesar, valBesar);
                setVal(inputKecil, valKecil);
                logs.push('Besar: ' + valBesar + ' • Kecil: ' + valKecil);
            } else if (visibleInputs.length >= 1) {
                const fallbackVal = valTotal || valBesar || valKecil;
                if (fallbackVal) {
                    setVal(visibleInputs[0], fallbackVal);
                    logs.push('Jumlah: ' + fallbackVal);
                }
            }

            const b64 = '\(photoBase64)';
            const fileInputs = document.querySelectorAll('input[type="file"]');
            if (b64 !== '' && fileInputs.length > 0) {
                const byteChars = atob(b64);
                const byteNumbers = new Array(byteChars.length);
                for (let i = 0; i < byteChars.length; i++) {
                    byteNumbers[i] = byteChars.charCodeAt(i);
                }
                const file = new File([new Uint8Array(byteNumbers)], 'ompreng_' + Date.now() + '.jpg', { type: 'image/jpeg' });

                fileInputs.forEach(input => {
                    const dt = new DataTransfer();
                    dt.items.add(file);
                    input.files = dt.files;
                    input.dispatchEvent(new Event('change', { bubbles: true }));
                    input.dispatchEvent(new Event('input', { bubbles: true }));
                });
                logs.push('Foto OK');
            }

            return logs.length > 0 ? logs.join(' | ') : 'Form belum terlihat, scroll ke bawah lalu coba lagi';
        })();
        """
        webView.evaluateJavaScript(js) { res, _ in
            if let msg = res as? String { DispatchQueue.main.async { onStatus(msg) } }
        }
    }

    func clickSelesaiButton(onStatus: @escaping (String) -> Void) {
        let js = """
        (function() {
            const buttons = Array.from(document.querySelectorAll('button, input[type="submit"], a.btn'));
            const target = buttons.find(b => {
                const txt = (b.innerText || b.value || '').toLowerCase();
                return txt.includes('selesai') || txt.includes('simpan') || txt.includes('kirim') || txt.includes('submit');
            });
            if (target) {
                target.click();
                return 'Selesai diklik!';
            }
            return 'Tombol Selesai tidak ditemukan';
        })();
        """
        webView.evaluateJavaScript(js) { res, _ in
            if let msg = res as? String { DispatchQueue.main.async { onStatus(msg) } }
        }
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            webView.load(URLRequest(url: url))
        }
        return nil
    }
}
