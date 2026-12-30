import SwiftUI
import SwiftData
import AVFoundation

public enum LearningTab: String, CaseIterable, Identifiable {
    case flashcards = "SM-2 Cards"
    case exams = "Exams"
    case language = "NLP/TTS"
    case knowledge = "Knowledge"
    public var id: String { rawValue }
}

public struct LearningKnowledgeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FlashcardRecord.nextReviewDate) private var cards: [FlashcardRecord]

    @State private var tab: LearningTab
    @State private var deckName = "Core"
    @State private var frontText = ""
    @State private var backText = ""
    @State private var revealedCardID: UUID? = nil

    // Exams
    @State private var qIndex = 0
    @State private var selectedOpt: Int? = nil
    @State private var score = 0
    @State private var answered = 0

    // NLP / TTS
    @State private var nlpText = "OMNIOS provides reliable offline tools on Apple devices in Cupertino and Detroit."
    @State private var ttsSynth = AVSpeechSynthesizer()

    // Knowledge
    @State private var kbQuery = ""

    public init(initialTab: LearningTab = .flashcards) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Learning, NLP & Knowledge",
                    subtitle: "SM-2 spaced repetition flashcards, practice exams, Apple NaturalLanguage analysis, TTS & bundled encyclopedia.",
                    icon: "graduationcap.fill",
                    personality: DivisionSector.knowledge.personality,
                    provenance: .reference,
                    divisionLabel: "DIV 11 · 39 · 43 · 54"
                )
                OMNIOSSegmentedControl(items: LearningTab.allCases, selection: $tab, accent: OMNIOSColors.amber) { $0.rawValue }
                switch tab {
                case .flashcards: flashcardsSection
                case .exams: examsSection
                case .language: languageSection
                case .knowledge: knowledgeSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private var flashcardsSection: some View {
        let due = cards.filter { $0.nextReviewDate <= Date() }
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.amber) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Create Flashcard (SM-2 Scheduler)")
                    TextField("Deck", text: $deckName).textFieldStyle(.roundedBorder)
                    TextField("Front (prompt)", text: $frontText).textFieldStyle(.roundedBorder)
                    TextField("Back (answer)", text: $backText).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Add Card", icon: "plus", accent: OMNIOSColors.amber) {
                        guard !frontText.isEmpty, !backText.isEmpty else { return }
                        modelContext.insert(FlashcardRecord(deckName: deckName, front: frontText, back: backText))
                        frontText = ""; backText = ""
                        try? modelContext.save()
                    }
                }
            }
            OMNIOSStatusPill("Due Now: \(due.count) / \(cards.count) cards", color: OMNIOSColors.amber)
            if let current = due.first {
                OMNIOSCard(accent: OMNIOSColors.teal, elevated: true) {
                    VStack(spacing: 12) {
                        Text(current.deckName.uppercased()).font(OMNIOSTypography.eyebrow).foregroundStyle(OMNIOSColors.teal)
                        Text(current.front).font(OMNIOSTypography.title3).multilineTextAlignment(.center)
                        if revealedCardID == current.id {
                            OMNIOSDivider()
                            Text(current.back).font(OMNIOSTypography.body).foregroundStyle(OMNIOSColors.accent)
                            HStack(spacing: 8) {
                                OMNIOSButton("Again", kind: .destructive, compact: true) { current.review(quality: 1); revealedCardID = nil; try? modelContext.save() }
                                OMNIOSButton("Good", compact: true, accent: OMNIOSColors.cyan) { current.review(quality: 4); revealedCardID = nil; try? modelContext.save() }
                                OMNIOSButton("Easy", compact: true, accent: OMNIOSColors.accent) { current.review(quality: 5); revealedCardID = nil; try? modelContext.save() }
                            }
                        } else {
                            OMNIOSButton("Show Answer", kind: .secondary) { revealedCardID = current.id }
                        }
                    }
                }
            }
        }
    }

    private var examsSection: some View {
        let qs = ReferenceLibrary.examQuestions
        let q = qs[qIndex % qs.count]
        return OMNIOSCard(accent: OMNIOSColors.amber) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    OMNIOSStatusPill(q.category, color: OMNIOSColors.amber)
                    Spacer()
                    Text("Score: \(score)/\(answered)").font(OMNIOSTypography.codeSmall)
                }
                Text(q.prompt).font(OMNIOSTypography.headline)
                ForEach(Array(q.options.enumerated()), id: \.offset) { idx, opt in
                    Button {
                        guard selectedOpt == nil else { return }
                        selectedOpt = idx; answered += 1
                        if idx == q.correctIndex { score += 1; OMNIOSHaptics.notify(.success) } else { OMNIOSHaptics.notify(.error) }
                    } label: {
                        HStack {
                            Text(opt).font(OMNIOSTypography.subheadline).foregroundStyle(OMNIOSColors.textPrimary)
                            Spacer()
                            if let sel = selectedOpt {
                                if idx == q.correctIndex { Image(systemName: "checkmark.circle.fill").foregroundStyle(OMNIOSColors.accent) }
                                else if idx == sel { Image(systemName: "xmark.circle.fill").foregroundStyle(OMNIOSColors.coral) }
                            }
                        }
                        .padding(10)
                        .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
                if selectedOpt != nil {
                    Text(q.explanation).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                    OMNIOSButton("Next Question", accent: OMNIOSColors.amber) {
                        selectedOpt = nil; qIndex = (qIndex + 1) % qs.count
                    }
                }
            }
        }
    }

    private var languageSection: some View {
        let analysis = TextAnalysisEngine.analyze(nlpText)
        return OMNIOSCard(accent: OMNIOSColors.teal) {
            VStack(alignment: .leading, spacing: 10) {
                OMNIOSSectionHeader("On-Device NLP & Speech", eyebrow: "NaturalLanguage + AVSpeech")
                TextField("Paste text to analyze...", text: $nlpText, axis: .vertical).lineLimit(3...7).textFieldStyle(.roundedBorder)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    OMNIOSMetricTile(label: "Language", value: analysis.languageCode, accent: OMNIOSColors.teal)
                    OMNIOSMetricTile(label: "Sentiment", value: String(format: "%+.2f", analysis.sentimentScore), detail: "-1 neg to +1 pos", accent: analysis.sentimentScore >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                    OMNIOSMetricTile(label: "Words", value: "\(analysis.wordCount)", detail: "\(analysis.sentenceCount) sent", accent: OMNIOSColors.cyan)
                    OMNIOSMetricTile(label: "Read Time", value: "\(analysis.readingTimeSeconds)s", detail: "@220 wpm", accent: OMNIOSColors.amber)
                }
                if !analysis.entities.isEmpty {
                    Text("Entities: " + analysis.entities.joined(separator: ", ")).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                }
                if !analysis.topWords.isEmpty {
                    Text("Keywords: " + analysis.topWords.map { "\($0.word)(\($0.count))" }.joined(separator: " · ")).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                }
                HStack(spacing: 8) {
                    OMNIOSButton("Speak (TTS)", icon: "speaker.wave.2.fill", compact: true, accent: OMNIOSColors.teal) {
                        let utt = AVSpeechUtterance(string: nlpText)
                        ttsSynth.stopSpeaking(at: .immediate)
                        ttsSynth.speak(utt)
                    }
                    OMNIOSButton("Stop", kind: .secondary, compact: true) { ttsSynth.stopSpeaking(at: .immediate) }
                }
            }
        }
    }

    private var knowledgeSection: some View {
        let filtered = ReferenceLibrary.articles.filter {
            kbQuery.isEmpty || $0.title.localizedCaseInsensitiveContains(kbQuery) || $0.content.localizedCaseInsensitiveContains(kbQuery) || $0.category.localizedCaseInsensitiveContains(kbQuery)
        }
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSSearchBar(text: $kbQuery, placeholder: "Search bundled offline encyclopedia...")
            ForEach(filtered) { art in
                OMNIOSExpandableSection(art.title, subtitle: art.category, icon: "book.fill", accent: OMNIOSColors.amber) {
                    Text(art.content).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                }
            }
        }
    }
}
