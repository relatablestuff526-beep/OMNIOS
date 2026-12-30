import SwiftUI
import SwiftData

public struct LogisticsInventoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \InventoryItemRecord.updatedAt, order: .reverse) private var items: [InventoryItemRecord]

    @State private var name = ""
    @State private var sku = ""
    @State private var qty = "1"
    @State private var cost = "0"
    @State private var domain = "Warehouse"
    @State private var barcodeMode = "QR"
    @State private var dimL: Double = 16
    @State private var dimW: Double = 12
    @State private var dimH: Double = 10

    public init() {}

    public var body: some View {
        let lowStock = items.filter { $0.quantity <= $0.minThreshold && $0.minThreshold > 0 }.count
        let totalVal = items.reduce(0.0) { $0 + Double($1.quantity) * $1.unitCost }
        let dimWeight = (dimL * dimW * dimH) / 139.0

        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Smart Inventory & Logistics",
                    subtitle: "Unified SKU ledger, low-stock alerts, DIM weight calculator & QR/Code128 barcode labels.",
                    icon: "barcode.viewfinder",
                    personality: DivisionSector.operations.personality,
                    provenance: .userEntered,
                    divisionLabel: "DIV 25 · 56"
                )
                HStack(spacing: 8) {
                    OMNIOSMetricTile(label: "SKUs", value: "\(items.count)", accent: OMNIOSColors.cyan)
                    OMNIOSMetricTile(label: "Low Stock", value: "\(lowStock)", accent: lowStock > 0 ? OMNIOSColors.coral : OMNIOSColors.accent)
                    OMNIOSMetricTile(label: "Valuation", value: String(format: "$%.0f", totalVal), accent: OMNIOSColors.accent)
                }
                OMNIOSCard {
                    VStack(spacing: 8) {
                        TextField("Item Name", text: $name).textFieldStyle(.roundedBorder)
                        HStack {
                            TextField("SKU / Serial", text: $sku).textFieldStyle(.roundedBorder)
                            TextField("Qty", text: $qty).keyboardType(.numberPad).frame(width: 60).textFieldStyle(.roundedBorder)
                            TextField("$", text: $cost).keyboardType(.decimalPad).frame(width: 72).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            Picker("Domain", selection: $domain) {
                                ForEach(["Warehouse", "Household", "Emergency", "Equipment", "Radio"], id: \.self) { Text($0) }
                            }
                            Spacer()
                            OMNIOSButton("Add Item", compact: true) {
                                guard !name.isEmpty else { return }
                                modelContext.insert(InventoryItemRecord(domain: domain, name: name, skuOrSerial: sku.isEmpty ? "SKU-\(Int.random(in: 100...999))" : sku, quantity: Int(qty) ?? 1, minThreshold: 2, unitCost: Double(cost) ?? 0))
                                name = ""; sku = ""; qty = "1"; cost = "0"
                                try? modelContext.save()
                            }
                        }
                    }
                }
                OMNIOSCard(accent: OMNIOSColors.cyan) {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Barcode / QR Label Studio")
                        Picker("Format", selection: $barcodeMode) { Text("QR").tag("QR"); Text("Code128").tag("Code128") }.pickerStyle(.segmented)
                        let sample = items.first?.skuOrSerial ?? "OMNIOS-INV-001"
                        if barcodeMode == "QR", let img = BarcodeEngine.generateQR(from: sample, scale: 6) {
                            Image(uiImage: img).interpolation(.none).resizable().scaledToFit().frame(height: 120).padding(8).background(Color.white, in: RoundedRectangle(cornerRadius: 8))
                        } else if let img = BarcodeEngine.generateCode128(from: sample, scale: 3) {
                            Image(uiImage: img).interpolation(.none).resizable().scaledToFit().frame(height: 80).padding(8).background(Color.white, in: RoundedRectangle(cornerRadius: 8))
                        }
                        OMNIOSDivider()
                        OMNIOSSliderRow("Length", value: $dimL, in: 2...48, format: "%.0f", unit: " in")
                        OMNIOSSliderRow("Width", value: $dimW, in: 2...48, format: "%.0f", unit: " in")
                        OMNIOSSliderRow("Height", value: $dimH, in: 2...48, format: "%.0f", unit: " in")
                        Text(String(format: "DIM Weight (÷139): %.2f lb", dimWeight)).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                    }
                }
                ForEach(items) { it in
                    OMNIOSCard(padding: 12) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(it.name).font(OMNIOSTypography.headline)
                                Text("\(it.domain) · \(it.skuOrSerial) · Qty \(it.quantity)").font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textSecondary)
                            }
                            Spacer()
                            Stepper("", value: Binding(get: { it.quantity }, set: { it.quantity = max(0, $0); try? modelContext.save() }), in: 0...9999).labelsHidden()
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
