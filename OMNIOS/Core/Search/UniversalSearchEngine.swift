import Foundation
import SwiftData

public enum SearchResultCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case division = "Divisions"
    case tool = "Quick Actions"
    case task = "Tasks"
    case note = "Notes"
    case project = "Projects"
    case knowledge = "Knowledge"
    case flashcard = "Flashcards"
    case inventory = "Inventory"
    case finance = "Finance"
    case workflow = "Workflows"

    public var id: String { rawValue }
}

public struct UniversalSearchResult: Identifiable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let category: SearchResultCategory
    public let icon: String
    public let route: ModuleRoute
    public let score: Int

    public init(id: String, title: String, subtitle: String, category: SearchResultCategory, icon: String, route: ModuleRoute, score: Int) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.category = category
        self.icon = icon
        self.route = route
        self.score = score
    }
}

public enum UniversalSearchEngine {
    public static func score(query: String, title: String, body: String, keywords: [String] = []) -> Int {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return 0 }
        let t = title.lowercased()
        let b = body.lowercased()
        let tokens = q.split(separator: " ").map(String.init)
        var total = 0

        if t == q { total += 120 }
        else if t.hasPrefix(q) { total += 80 }
        else if t.contains(q) { total += 55 }

        for kw in keywords {
            let k = kw.lowercased()
            if k == q { total += 60 }
            else if k.contains(q) { total += 35 }
        }
        if b.contains(q) { total += 22 }

        for token in tokens {
            if t.contains(token) { total += 18 }
            if keywords.contains(where: { $0.lowercased().contains(token) }) { total += 12 }
            if b.contains(token) { total += 6 }
        }
        return total
    }

    @MainActor
    public static func search(query: String, in context: ModelContext, filter: SearchResultCategory = .all, limit: Int = 60) -> [UniversalSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var results: [UniversalSearchResult] = []

        if trimmed.isEmpty {
            return DivisionCatalog.all.prefix(12).map {
                UniversalSearchResult(
                    id: $0.id,
                    title: $0.name,
                    subtitle: "Div \($0.divisionNumber) · \($0.subtitle)",
                    category: .division,
                    icon: $0.icon,
                    route: $0.route,
                    score: 100 - $0.divisionNumber
                )
            }
        }

        // 1. Divisions & Actions
        if filter == .all || filter == .division || filter == .tool {
            for mod in DivisionCatalog.all {
                let s = score(query: trimmed, title: mod.name, body: mod.description + " " + mod.capabilities.joined(separator: " "), keywords: mod.keywords + [mod.shortName, "div \(mod.divisionNumber)"])
                if s > 0 && (filter == .all || filter == .division) {
                    results.append(UniversalSearchResult(id: mod.id, title: mod.name, subtitle: "Division \(mod.divisionNumber) · \(mod.subtitle)", category: .division, icon: mod.icon, route: mod.route, score: s))
                }
                if filter == .all || filter == .tool {
                    for action in mod.actions {
                        let aScore = score(query: trimmed, title: action, body: mod.name, keywords: mod.keywords)
                        if aScore > 0 {
                            results.append(UniversalSearchResult(id: "\(mod.id).\(action)", title: action, subtitle: "Action in \(mod.shortName)", category: .tool, icon: "bolt.circle.fill", route: mod.route, score: aScore - 2))
                        }
                    }
                }
            }
        }

        // 2. Tasks
        if filter == .all || filter == .task {
            let tasks = (try? context.fetch(FetchDescriptor<TaskRecord>())) ?? []
            for t in tasks {
                let s = score(query: trimmed, title: t.title, body: t.notes + " " + t.status)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "task.\(t.id)", title: t.title, subtitle: "Task · \(t.status)", category: .task, icon: "checkmark.circle", route: .productivity, score: s))
                }
            }
        }

        // 3. Notes
        if filter == .all || filter == .note {
            let notes = (try? context.fetch(FetchDescriptor<NoteRecord>())) ?? []
            for n in notes {
                let s = score(query: trimmed, title: n.title, body: n.bodyText + " " + n.tagsCSV)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "note.\(n.id)", title: n.title, subtitle: "\(n.category) · Updated locally", category: .note, icon: "note.text", route: .productivity, score: s))
                }
            }
        }

        // 4. Projects
        if filter == .all || filter == .project {
            let projects = (try? context.fetch(FetchDescriptor<ProjectRecord>())) ?? []
            for p in projects {
                let s = score(query: trimmed, title: p.name, body: p.summary + " " + p.status)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "proj.\(p.id)", title: p.name, subtitle: "Project · \(p.status)", category: .project, icon: "folder.fill", route: .projectMgmt, score: s))
                }
            }
        }

        // 5. Inventory
        if filter == .all || filter == .inventory {
            let items = (try? context.fetch(FetchDescriptor<InventoryItemRecord>())) ?? []
            for item in items {
                let s = score(query: trimmed, title: item.name, body: item.skuOrSerial + " " + item.domain + " " + item.location)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "inv.\(item.id)", title: item.name, subtitle: "\(item.domain) · Qty \(item.quantity)", category: .inventory, icon: "shippingbox.fill", route: .logistics, score: s))
                }
            }
        }

        // 6. Flashcards
        if filter == .all || filter == .flashcard {
            let cards = (try? context.fetch(FetchDescriptor<FlashcardRecord>())) ?? []
            for c in cards {
                let s = score(query: trimmed, title: c.front, body: c.back + " " + c.deckName)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "card.\(c.id)", title: c.front, subtitle: "Flashcard · \(c.deckName)", category: .flashcard, icon: "rectangle.on.rectangle.angled", route: .learning, score: s))
                }
            }
        }

        // 7. Finance transactions
        if filter == .all || filter == .finance {
            let txs = (try? context.fetch(FetchDescriptor<TransactionRecord>())) ?? []
            for tx in txs {
                let s = score(query: trimmed, title: tx.title, body: tx.category + " " + tx.notes)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "tx.\(tx.id)", title: tx.title, subtitle: String(format: "%@ · $%.2f", tx.category, tx.amount), category: .finance, icon: "dollarsign.circle", route: .finance, score: s))
                }
            }
        }

        // 8. Workflows
        if filter == .all || filter == .workflow {
            let wfs = (try? context.fetch(FetchDescriptor<AutomationWorkflowRecord>())) ?? []
            for wf in wfs {
                let s = score(query: trimmed, title: wf.name, body: wf.summary)
                if s > 0 {
                    results.append(UniversalSearchResult(id: "wf.\(wf.id)", title: wf.name, subtitle: "Workflow · \(wf.triggerType)", category: .workflow, icon: "gearshape.2.fill", route: .automation, score: s))
                }
            }
        }

        // 9. Bundled Reference Knowledge Base (never searches Vault plaintext secrets!)
        if filter == .all || filter == .knowledge {
            for article in ReferenceLibrary.articles {
                let s = score(query: trimmed, title: article.title, body: article.content, keywords: article.tags + [article.category])
                if s > 0 {
                    results.append(UniversalSearchResult(id: "kb.\(article.id)", title: article.title, subtitle: "Knowledge · \(article.category)", category: .knowledge, icon: "book.fill", route: .knowledgeBase, score: s))
                }
            }
        }

        return Array(results.sorted { $0.score > $1.score }.prefix(limit))
    }
}
