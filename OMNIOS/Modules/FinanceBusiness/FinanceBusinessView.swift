import SwiftUI
import SwiftData

public enum FinanceTab: String, CaseIterable, Identifiable {
    case ledger = "Ledger"
    case calculators = "Loans/TVM"
    case business = "Business"
    case unitCompare = "Unit Shop"
    public var id: String { rawValue }
}

public struct FinanceBusinessView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FinancialAccountRecord.updatedAt, order: .reverse) private var accounts: [FinancialAccountRecord]
    @Query(sort: \TransactionRecord.date, order: .reverse) private var txs: [TransactionRecord]
    @Query(sort: \BusinessDocumentRecord.createdAt, order: .reverse) private var docs: [BusinessDocumentRecord]

    @State private var tab: FinanceTab
    @State private var txTitle = ""
    @State private var txAmount = ""
    @State private var txCategory = "General"
    @State private var txIsExpense = true

    @State private var acctName = ""
    @State private var acctBalance = ""
    @State private var acctType = "Checking"

    // Calculators
    @State private var principal: Double = 25000
    @State private var apr: Double = 6.5
    @State private var termMonths: Double = 60
    @State private var monthlyContrib: Double = 400
    @State private var years: Double = 10
    @State private var costPrice: Double = 40
    @State private var sellPrice: Double = 75
    @State private var fxAmount: Double = 100
    @State private var fxRate: Double = 0.92

    // Business
    @State private var bizClient = ""
    @State private var bizAmount = ""
    @State private var bizKind = "Invoice"
    @State private var exportedPDFName: String? = nil

    // Unit Price Compare
    @State private var priceA: Double = 4.99
    @State private var qtyA: Double = 16
    @State private var priceB: Double = 8.49
    @State private var qtyB: Double = 32

    public init(initialTab: FinanceTab = .ledger) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Finance & Business Suite",
                    subtitle: "Manual ledger, net worth, cash flow charts, loans/compound interest, PDF invoices & unit price math.",
                    icon: "chart.line.uptrend.xyaxis",
                    personality: DivisionSector.finance.personality,
                    provenance: .userEntered,
                    divisionLabel: "DIV 04 · 24 · 49"
                )
                OMNIOSSegmentedControl(items: FinanceTab.allCases, selection: $tab) { $0.rawValue }
                switch tab {
                case .ledger: ledgerSection
                case .calculators: calculatorsSection
                case .business: businessSection
                case .unitCompare: unitCompareSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private var ledgerSection: some View {
        let netWorth = accounts.reduce(0.0) { $0 + ($1.type == "Debt" || $1.type == "Credit" ? -abs($1.balance) : $1.balance) }
        let income = txs.filter { $0.amount > 0 }.reduce(0) { $0 + $1.amount }
        let expense = txs.filter { $0.amount < 0 }.reduce(0) { $0 + abs($1.amount) }
        let byCat = Dictionary(grouping: txs.filter { $0.amount < 0 }, by: \.category)
            .map { OMNIOSChartPoint(label: $0.key, value: $0.value.reduce(0) { $0 + abs($1.amount) }) }

        return VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                OMNIOSMetricTile(label: "Net Worth", value: String(format: "$%.2f", netWorth), detail: "\(accounts.count) manual accts", accent: netWorth >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                OMNIOSMetricTile(label: "Cash Flow", value: String(format: "$%.2f", income - expense), detail: "In $\(Int(income)) · Out $\(Int(expense))", accent: OMNIOSColors.cyan)
            }
            if !byCat.isEmpty {
                OMNIOSCard {
                    OMNIOSSectionHeader("Expenses by Category")
                    OMNIOSDonutChart(segments: byCat)
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Add Transaction")
                    TextField("Description", text: $txTitle).textFieldStyle(.roundedBorder)
                    HStack {
                        TextField("Amount", text: $txAmount).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                        Picker("Cat", selection: $txCategory) {
                            ForEach(["General", "Food", "Housing", "Auto", "Tech", "Salary", "Utilities"], id: \.self) { Text($0) }
                        }.pickerStyle(.menu)
                    }
                    HStack {
                        Toggle("Expense", isOn: $txIsExpense).tint(OMNIOSColors.coral)
                        OMNIOSButton("Log", compact: true) {
                            guard let amt = Double(txAmount), !txTitle.isEmpty else { return }
                            modelContext.insert(TransactionRecord(title: txTitle, amount: txIsExpense ? -abs(amt) : abs(amt), category: txCategory))
                            txTitle = ""; txAmount = ""
                            try? modelContext.save()
                        }
                    }
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Add Manual Account")
                    TextField("Account Name", text: $acctName).textFieldStyle(.roundedBorder)
                    HStack {
                        TextField("Balance", text: $acctBalance).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                        Picker("Type", selection: $acctType) {
                            ForEach(["Checking", "Savings", "Investment", "Cash", "Credit", "Debt"], id: \.self) { Text($0) }
                        }.pickerStyle(.menu)
                        OMNIOSButton("Add", compact: true) {
                            guard let b = Double(acctBalance), !acctName.isEmpty else { return }
                            modelContext.insert(FinancialAccountRecord(name: acctName, type: acctType, balance: b))
                            acctName = ""; acctBalance = ""
                            try? modelContext.save()
                        }
                    }
                }
            }
            ForEach(txs.prefix(20)) { tx in
                OMNIOSCard(padding: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(tx.title).font(OMNIOSTypography.subheadline.weight(.semibold))
                            Text("\(tx.category) · \(tx.date.formatted(date: .abbreviated, time: .omitted))").font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                        }
                        Spacer()
                        Text(String(format: "%@$%.2f", tx.amount >= 0 ? "+" : "-", abs(tx.amount)))
                            .font(OMNIOSTypography.metricSmall)
                            .foregroundStyle(tx.amount >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                    }
                }
            }
        }
    }

    private var calculatorsSection: some View {
        let pmt = FinanceMath.monthlyLoanPayment(principal: principal, annualRatePercent: apr, months: Int(termMonths))
        let totalInterest = pmt * termMonths - principal
        let fv = FinanceMath.compoundFutureValue(principal: principal, monthlyContribution: monthlyContrib, annualRatePercent: apr, years: years)
        let mm = FinanceMath.marginAndMarkup(cost: costPrice, price: sellPrice)

        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(spacing: 10) {
                    OMNIOSSectionHeader("Loan & Compound Interest", eyebrow: "Calculated")
                    OMNIOSSliderRow("Principal", value: $principal, in: 500...500000, step: 500, format: "%.0f", unit: " $")
                    OMNIOSSliderRow("APR", value: $apr, in: 0...25, step: 0.1, format: "%.1f", unit: "%")
                    OMNIOSSliderRow("Loan Term", value: $termMonths, in: 6...360, step: 6, format: "%.0f", unit: " mo")
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "Monthly Pmt", value: String(format: "$%.2f", pmt), accent: OMNIOSColors.accent)
                        OMNIOSMetricTile(label: "Total Interest", value: String(format: "$%.0f", max(0, totalInterest)), accent: OMNIOSColors.amber)
                    }
                    OMNIOSDivider()
                    OMNIOSSliderRow("Monthly Contrib", value: $monthlyContrib, in: 0...5000, step: 50, format: "%.0f", unit: " $")
                    OMNIOSSliderRow("Horizon", value: $years, in: 1...40, step: 1, format: "%.0f", unit: " yr")
                    OMNIOSMetricTile(label: "Future Value", value: String(format: "$%.2f", fv), detail: "Monthly compounded", accent: OMNIOSColors.cyan)
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Profit Margin & Manual FX")
                    OMNIOSSliderRow("Unit Cost", value: $costPrice, in: 1...1000, format: "%.0f", unit: " $")
                    OMNIOSSliderRow("Sell Price", value: $sellPrice, in: 1...2000, format: "%.0f", unit: " $")
                    Text(String(format: "Profit $%.2f · Margin %.1f%% · Markup %.1f%%", mm.profit, mm.marginPercent, mm.markupPercent))
                        .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                    OMNIOSDivider()
                    OMNIOSSliderRow("FX Base", value: $fxAmount, in: 1...10000, format: "%.0f", unit: "")
                    OMNIOSSliderRow("Manual Rate", value: $fxRate, in: 0.01...200, step: 0.01, format: "%.2f", unit: "")
                    Text(String(format: "Converted: %.2f (user-entered rate — no live FX feed)", fxAmount * fxRate))
                        .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                }
            }
        }
    }

    private var businessSection: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Invoices, Quotes & Clients", eyebrow: "Div 24")
                    Picker("Type", selection: $bizKind) {
                        ForEach(["Invoice", "Quote", "Order", "Customer", "Supplier"], id: \.self) { Text($0) }
                    }.pickerStyle(.segmented)
                    TextField("Counterparty / Client Name", text: $bizClient).textFieldStyle(.roundedBorder)
                    TextField("Amount ($)", text: $bizAmount).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Save Document", icon: "doc.badge.plus") {
                        guard !bizClient.isEmpty else { return }
                        let code = "\(bizKind.prefix(3).uppercased())-\(Int.random(in: 1000...9999))"
                        modelContext.insert(BusinessDocumentRecord(kind: bizKind, referenceCode: code, counterparty: bizClient, amount: Double(bizAmount) ?? 0))
                        bizClient = ""; bizAmount = ""
                        try? modelContext.save()
                    }
                    if let exportedPDFName {
                        OMNIOSStatusPill("PDF saved: \(exportedPDFName)", color: OMNIOSColors.accent, icon: "checkmark.circle")
                    }
                }
            }
            ForEach(docs) { d in
                OMNIOSCard(padding: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(d.referenceCode) · \(d.counterparty)").font(OMNIOSTypography.subheadline.weight(.semibold))
                            Text(String(format: "%@ · $%.2f · %@", d.kind, d.amount, d.status)).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textSecondary)
                        }
                        Spacer()
                        OMNIOSButton("PDF", icon: "doc.richtext", kind: .ghost, compact: true) {
                            let pdf = PDFEngine.createTextPDF(
                                title: "\(d.kind) \(d.referenceCode)",
                                subtitle: "Prepared offline via OMNIOS Business Suite",
                                body: "Counterparty: \(d.counterparty)\nStatus: \(d.status)\nAmount Due: $\(String(format: "%.2f", d.amount))\nDate: \(d.createdAt.formatted(date: .long, time: .omitted))\n\nNotes:\n\(d.notes.isEmpty ? "Thank you for your business." : d.notes)"
                            )
                            if let url = try? FileManagerService.writeData(pdf, named: "\(d.referenceCode).pdf") {
                                exportedPDFName = url.lastPathComponent
                            }
                        }
                    }
                }
            }
        }
    }

    private var unitCompareSection: some View {
        let unitA = qtyA > 0 ? priceA / qtyA : 0
        let unitB = qtyB > 0 ? priceB / qtyB : 0
        let winner = unitA <= unitB ? "Option A saves \(String(format: "%.1f%%", unitB > 0 ? (1 - unitA/unitB)*100 : 0))" : "Option B saves \(String(format: "%.1f%%", unitA > 0 ? (1 - unitB/unitA)*100 : 0))"

        return OMNIOSCard(accent: OMNIOSColors.accent) {
            VStack(spacing: 10) {
                OMNIOSSectionHeader("Unit Price Comparator", eyebrow: "Div 49")
                OMNIOSSliderRow("Option A Price", value: $priceA, in: 0.5...200, step: 0.1, format: "%.2f", unit: " $")
                OMNIOSSliderRow("Option A Units", value: $qtyA, in: 1...200, step: 1, format: "%.0f", unit: "")
                OMNIOSSliderRow("Option B Price", value: $priceB, in: 0.5...200, step: 0.1, format: "%.2f", unit: " $")
                OMNIOSSliderRow("Option B Units", value: $qtyB, in: 1...200, step: 1, format: "%.0f", unit: "")
                HStack(spacing: 10) {
                    OMNIOSMetricTile(label: "Unit A", value: String(format: "$%.3f", unitA), accent: unitA <= unitB ? OMNIOSColors.accent : OMNIOSColors.slate)
                    OMNIOSMetricTile(label: "Unit B", value: String(format: "$%.3f", unitB), accent: unitB < unitA ? OMNIOSColors.accent : OMNIOSColors.slate)
                }
                OMNIOSStatusPill(winner, color: OMNIOSColors.accent, icon: "tag.fill")
            }
        }
    }
}
