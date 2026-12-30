import SwiftUI
import PhotosUI
import AVFoundation

public enum FilesMediaTab: String, CaseIterable, Identifiable {
    case browser = "Files/PDF"
    case photo = "Photo/EXIF"
    case audio = "Audio"
    case video = "Video"
    case converter = "Converter"
    public var id: String { rawValue }
}

@MainActor
private final class AudioStudioController: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var statusText = "Ready — Microphone requested only on Record."
    @Published var recordings: [LocalFileEntry] = []
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?

    func refresh() {
        recordings = FileManagerService.listContents(of: FileManagerService.audioDirectory)
    }

    func toggleRecord() async {
        if isRecording {
            recorder?.stop()
            isRecording = false
            statusText = "Saved recording locally."
            refresh()
            return
        }
        let granted = await PermissionCenter.requestMicrophone()
        guard granted else {
            statusText = "Microphone permission denied."
            return
        }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? session.setActive(true)
        let url = FileManagerService.audioDirectory.appendingPathComponent("memo-\(Int(Date().timeIntervalSince1970)).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        do {
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.record()
            isRecording = true
            statusText = "Recording AAC voice memo..."
        } catch {
            statusText = "Record error: \(error.localizedDescription)"
        }
    }

    func play(_ url: URL) {
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
            statusText = "Playing \(url.lastPathComponent)"
        } catch {
            statusText = "Playback failed: \(error.localizedDescription)"
        }
    }
}

public struct FilesMediaView: View {
    @State private var tab: FilesMediaTab
    @State private var currentDir = FileManagerService.exportsDirectory
    @State private var entries: [LocalFileEntry] = []
    @State private var newFolderName = ""
    @State private var pdfTitle = "OMNIOS Document"
    @State private var pdfBody = "Created locally without cloud dependencies."
    @State private var statusMessage: String? = nil

    // Photo Lab
    @State private var selectedPhoto: PhotosPickerItem? = nil
    @State private var loadedImage: UIImage? = nil
    @State private var exifRows: [(key: String, value: String)] = []
    @State private var histogram: ImageHistogram? = nil
    @State private var brightness: Double = 0
    @State private var contrast: Double = 1
    @State private var saturation: Double = 1

    // Audio
    @StateObject private var audioCtrl = AudioStudioController()

    // Video Calc
    @State private var vidBitrateMbps: Double = 25
    @State private var vidMinutes: Double = 10
    @State private var vidFPS: Double = 30

    // Converter
    @State private var convInput = "name,role,score\nAlice,Architect,98\nBob,Engineer,95"
    @State private var convMode = "CSV→JSON"
    @State private var convOutput = ""

    public init(initialTab: FilesMediaTab = .browser) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Files, Media & Converter",
                    subtitle: "Sandboxed files, PDF & ZIP creation, SHA-256 hashing, Photo EXIF/Histogram, Audio Studio & Data Converter.",
                    icon: "folder.fill.badge.gearshape",
                    personality: DivisionSector.filesMedia.personality,
                    provenance: .offline,
                    divisionLabel: "DIV 07 · 14 · 36 · 37 · 38 · 53"
                )
                OMNIOSSegmentedControl(items: FilesMediaTab.allCases, selection: $tab, accent: OMNIOSColors.indigo) { $0.rawValue }
                if let statusMessage {
                    OMNIOSStatusPill(statusMessage, color: OMNIOSColors.accent, icon: "checkmark.circle.fill")
                }
                switch tab {
                case .browser: browserSection
                case .photo: photoSection
                case .audio: audioSection
                case .video: videoSection
                case .converter: converterSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
        .onAppear {
            entries = FileManagerService.listContents(of: currentDir)
            audioCtrl.refresh()
        }
    }

    private var browserSection: some View {
        VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.indigo) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("PDF Generator & ZIP Builder")
                    TextField("PDF Title", text: $pdfTitle).textFieldStyle(.roundedBorder)
                    TextField("Content", text: $pdfBody, axis: .vertical).lineLimit(2...5).textFieldStyle(.roundedBorder)
                    HStack(spacing: 8) {
                        OMNIOSButton("Create PDF", icon: "doc.richtext", compact: true, accent: OMNIOSColors.indigo) {
                            let data = PDFEngine.createTextPDF(title: pdfTitle, subtitle: "OMNIOS Offline PDF Studio", body: pdfBody)
                            if let url = try? FileManagerService.writeData(data, named: "\(pdfTitle).pdf", in: currentDir) {
                                statusMessage = "Saved \(url.lastPathComponent)"
                                entries = FileManagerService.listContents(of: currentDir)
                            }
                        }
                        OMNIOSButton("Zip Folder", icon: "doc.zipper", kind: .secondary, compact: true) {
                            let files = entries.filter { !$0.isDirectory }.compactMap { e -> ArchiveEngine.ZipEntry? in
                                guard let d = try? Data(contentsOf: e.url) else { return nil }
                                return ArchiveEngine.ZipEntry(name: e.name, data: d)
                            }
                            let zip = ArchiveEngine.createZip(entries: files)
                            if let url = try? FileManagerService.writeData(zip, named: "omnios-bundle.zip", in: currentDir) {
                                statusMessage = "Zipped \(files.count) files → \(url.lastPathComponent)"
                                entries = FileManagerService.listContents(of: currentDir)
                            }
                        }
                    }
                    HStack {
                        TextField("New folder name", text: $newFolderName).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Mkdir", compact: true) {
                            guard !newFolderName.isEmpty else { return }
                            _ = try? FileManagerService.createFolder(name: newFolderName, in: currentDir)
                            newFolderName = ""
                            entries = FileManagerService.listContents(of: currentDir)
                        }
                    }
                }
            }
            OMNIOSCard {
                OMNIOSSectionHeader("Sandbox Files (\(entries.count))", eyebrow: currentDir.lastPathComponent)
                if entries.isEmpty {
                    Text("No files in this directory yet. Create a PDF or export a report.").font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textTertiary)
                } else {
                    ForEach(entries) { entry in
                        HStack {
                            Image(systemName: entry.isDirectory ? "folder.fill" : "doc.fill").foregroundStyle(OMNIOSColors.indigo)
                            VStack(alignment: .leading) {
                                Text(entry.name).font(OMNIOSTypography.subheadline).lineLimit(1)
                                Text(entry.formattedSize).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                            }
                            Spacer()
                            if !entry.isDirectory {
                                Button("SHA") {
                                    if let h = try? FileManagerService.sha256(of: entry.url) {
                                        statusMessage = "SHA-256: \(h.prefix(20))..."
                                    }
                                }.font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.cyan)
                            }
                            Button("Del", role: .destructive) {
                                try? FileManagerService.deleteItem(at: entry.url)
                                entries = FileManagerService.listContents(of: currentDir)
                            }.font(OMNIOSTypography.caption)
                        }
                    }
                }
            }
        }
    }

    private var photoSection: some View {
        VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.indigo) {
                VStack(spacing: 10) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Select Local Photo (Item-Only Access)", systemImage: "photo.on.rectangle.angled")
                            .font(OMNIOSTypography.headline)
                            .foregroundStyle(OMNIOSColors.indigo)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(OMNIOSColors.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .onChange(of: selectedPhoto) { _, item in
                        Task {
                            guard let data = try? await item?.loadTransferable(type: Data.self),
                                  let img = UIImage(data: data) else { return }
                            loadedImage = img
                            exifRows = ImageEngine.inspectMetadata(data)
                            histogram = ImageEngine.computeHistogram(for: img, bins: 24)
                        }
                    }
                    if let img = loadedImage {
                        let edited = ImageEngine.adjustColor(img, brightness: brightness, contrast: contrast, saturation: saturation)
                        Image(uiImage: edited).resizable().scaledToFit().frame(maxHeight: 220).clipShape(RoundedRectangle(cornerRadius: 12))
                        OMNIOSSliderRow("Brightness", value: $brightness, in: -0.5...0.5, step: 0.05, format: "%.2f", accent: OMNIOSColors.indigo)
                        OMNIOSSliderRow("Contrast", value: $contrast, in: 0.5...1.8, step: 0.05, format: "%.2f", accent: OMNIOSColors.indigo)
                        OMNIOSSliderRow("Saturation", value: $saturation, in: 0...2.0, step: 0.05, format: "%.2f", accent: OMNIOSColors.indigo)
                        OMNIOSButton("Strip EXIF & Save JPEG", icon: "checkmark.shield", accent: OMNIOSColors.mint) {
                            if let clean = ImageEngine.stripMetadata(from: edited),
                               let url = try? FileManagerService.writeData(clean, named: "clean-image.jpg", in: currentDir) {
                                statusMessage = "Saved metadata-stripped \(url.lastPathComponent)"
                                entries = FileManagerService.listContents(of: currentDir)
                            }
                        }
                    }
                }
            }
            if let hist = histogram {
                OMNIOSCard {
                    OMNIOSSectionHeader("Luminance Histogram")
                    OMNIOSBarChart(points: hist.luminance.enumerated().map { OMNIOSChartPoint(label: "\($0.offset)", value: Double($0.element)) }, accent: OMNIOSColors.cyan, height: 130)
                }
            }
            if !exifRows.isEmpty {
                OMNIOSCard {
                    OMNIOSSectionHeader("EXIF / Image Metadata")
                    OMNIOSDataTable(headers: ["Tag", "Value"], rows: exifRows.prefix(20).map { [$0.key, $0.value] }, accent: OMNIOSColors.indigo)
                }
            }
        }
    }

    private var audioSection: some View {
        OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(spacing: 10) {
                OMNIOSSectionHeader("Audio Recording Studio", eyebrow: "AVFoundation")
                Text(audioCtrl.statusText).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                OMNIOSButton(audioCtrl.isRecording ? "Stop Recording" : "Record Voice Memo", icon: audioCtrl.isRecording ? "stop.circle.fill" : "mic.circle.fill", accent: audioCtrl.isRecording ? OMNIOSColors.coral : OMNIOSColors.cyan) {
                    Task { await audioCtrl.toggleRecord() }
                }
                ForEach(audioCtrl.recordings) { rec in
                    HStack {
                        Text(rec.name).font(OMNIOSTypography.caption)
                        Spacer()
                        Text(rec.formattedSize).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                        Button("Play") { audioCtrl.play(rec.url) }.font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.accent)
                    }
                }
            }
        }
    }

    private var videoSection: some View {
        let totalMB = (vidBitrateMbps * (vidMinutes * 60)) / 8.0
        let totalFrames = Int(vidMinutes * 60 * vidFPS)
        return OMNIOSCard(accent: OMNIOSColors.indigo) {
            VStack(spacing: 10) {
                OMNIOSSectionHeader("Video Storage & Timecode Calculator", eyebrow: "Div 38")
                OMNIOSSliderRow("Bitrate", value: $vidBitrateMbps, in: 2...400, step: 2, format: "%.0f", unit: " Mbps", accent: OMNIOSColors.indigo)
                OMNIOSSliderRow("Duration", value: $vidMinutes, in: 1...240, step: 1, format: "%.0f", unit: " min", accent: OMNIOSColors.indigo)
                OMNIOSSliderRow("Frame Rate", value: $vidFPS, in: 24...120, step: 6, format: "%.0f", unit: " fps", accent: OMNIOSColors.indigo)
                HStack(spacing: 8) {
                    OMNIOSMetricTile(label: "Est. Size", value: totalMB >= 1000 ? String(format: "%.2f GB", totalMB / 1000) : String(format: "%.0f MB", totalMB), accent: OMNIOSColors.indigo)
                    OMNIOSMetricTile(label: "Total Frames", value: "\(totalFrames)", accent: OMNIOSColors.cyan)
                }
            }
        }
    }

    private var converterSection: some View {
        OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(spacing: 10) {
                OMNIOSSectionHeader("Universal Data Converter", eyebrow: "Div 53")
                Picker("Mode", selection: $convMode) {
                    ForEach(["CSV→JSON", "Text→Base64", "Base64→Text", "Text→Hex", "UPPERCASE", "Sort Lines"], id: \.self) { Text($0) }
                }.pickerStyle(.menu)
                TextField("Input text...", text: $convInput, axis: .vertical).lineLimit(3...6).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                OMNIOSButton("Convert Locally", icon: "arrow.triangle.2.circlepath", accent: OMNIOSColors.cyan) {
                    switch convMode {
                    case "CSV→JSON": convOutput = CodeToolsEngine.csvToJSON(convInput)
                    case "Text→Base64": convOutput = Data(convInput.utf8).base64EncodedString()
                    case "Base64→Text": convOutput = Data(base64Encoded: convInput).flatMap { String(data: $0, encoding: .utf8) } ?? "Invalid Base64"
                    case "Text→Hex": convOutput = Data(convInput.utf8).hexString
                    case "UPPERCASE": convOutput = convInput.uppercased()
                    case "Sort Lines": convOutput = convInput.components(separatedBy: .newlines).sorted().joined(separator: "\n")
                    default: convOutput = convInput
                    }
                }
                if !convOutput.isEmpty {
                    Text(convOutput).font(OMNIOSTypography.codeSmall).textSelection(.enabled).padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}
