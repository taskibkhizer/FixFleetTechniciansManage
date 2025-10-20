
import SwiftUI

@available(iOS 14.0, *)
struct PartItemDetailView: View {
    let part: PartItem
    
    private let tealColor = Color(red: 0.0, green: 0.5, blue: 0.5)
    private let brownColor = Color(red: 0.647, green: 0.165, blue: 0.165)
    private let mintColor = Color(red: 0.0, green: 0.733, blue: 0.6)
    private let indigoColor = Color(red: 0.294, green: 0.0, blue: 0.51)

    private func formattedDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        return partItemDateFormatter.string(from: date)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                VStack(spacing: 15) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(part.name)
                                .font(.largeTitle)
                                .fontWeight(.black)
                                .foregroundColor(.white)
                            Text("#\(part.partNumber)")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text(partItemCurrencyFormatter.string(from: NSNumber(value: part.salePrice)) ?? "N/A")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(Color(.systemYellow))
                            
                            Image(systemName: part.isAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(.white)
                            Text(part.isAvailable ? "In Stock" : "Unavailable")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.bottom, 5)

                    Text(part.partDescription)
                        .font(.callout)
                        .foregroundColor(.white.opacity(0.9))
                        .italic()
                        .multilineTextAlignment(.leading)
                        .padding(.top, 5)

                }
                .padding(20)
                .background(Color.blue)
                .cornerRadius(15)
                .shadow(radius: 5)
                .padding(.horizontal)

                
                PartItemDetailGroupBlock(title: "Pricing & Financials", iconName: "dollarsign.circle.fill") {
                    HStack(alignment: .top) {
                        VStack {
                            PartItemDetailFieldRow(title: "Cost Price", value: partItemCurrencyFormatter.string(from: NSNumber(value: part.costPrice)) ?? "N/A", iconName: "creditcard.fill", color: .red)
                            PartItemDetailFieldRow(title: "Markup Percentage", value: "\(part.markupPercentage)%", iconName: "percent", color: .purple)
                        }
                        VStack {
                            PartItemDetailFieldRow(title: "Unit Price", value: partItemCurrencyFormatter.string(from: NSNumber(value: part.unitPrice)) ?? "N/A", iconName: "chart.bar.fill", color: .green)
                            PartItemDetailFieldRow(title: "Sale Price", value: partItemCurrencyFormatter.string(from: NSNumber(value: part.salePrice)) ?? "N/A", iconName: "banknote.fill", color: .orange)
//                            PartItemDetailFieldRow(title: "Tax Amount", value: partItemCurrencyFormatter.string(from: NSNumber(value: part.taxAmount)) ?? "N/A", iconName: "building.columns.fill", color: tealColor)
                        }
                    }
                }
                .padding(.horizontal)
                
                
                PartItemDetailGroupBlock(title: "Inventory & Logistics", iconName: "tray.full.fill") {
                    HStack(alignment: .top) {
                        VStack {
                            PartItemDetailFieldRow(title: "Quantity in Stock", value: "\(part.quantityInStock)", iconName: "square.stack.3d.up.fill", color: .blue)
                            PartItemDetailFieldRow(title: "Reorder Level", value: "\(part.reorderLevel)", iconName: "arrow.up.bin.fill", color: .red)
                            PartItemDetailFieldRow(title: "Location Rack", value: part.locationRack, iconName: "map.pin.wave.fill", color: .orange)
                            PartItemDetailFieldRow(title: "Category", value: part.category, iconName: "folder.fill", color: .purple)
                        }
                        VStack {
                            PartItemDetailFieldRow(title: "Minimum Required", value: "\(part.minimumRequired)", iconName: "exclamationmark.triangle.fill", color: .yellow)
                            PartItemDetailFieldRow(title: "Reorder Quantity", value: "\(part.reorderQuantity)", iconName: "arrow.down.bin.fill", color: .green)
                            PartItemDetailFieldRow(title: "Condition", value: part.condition, iconName: "list.bullet.clipboard.fill", color: Color(red: 0.0, green: 1.0, blue: 1.0))
                            PartItemDetailFieldRow(title: "Is Available", value: part.isAvailable ? "Yes" : "No", iconName: "checkmark.shield.fill", color: .pink)
                        }
                    }
                }
                .padding(.horizontal)
                
                
                PartItemDetailGroupBlock(title: "Supplier & Dates", iconName: "truck.box.fill") {
                    HStack(alignment: .top) {
                        VStack {
                            PartItemDetailFieldRow(title: "Supplier Name", value: part.supplierName, iconName: "person.2.fill", color: .pink)
                            PartItemDetailFieldRow(title: "Purchase Date", value: formattedDate(part.purchaseDate), iconName: "calendar.badge.plus", color: brownColor)
                            PartItemDetailFieldRow(title: "Added By", value: part.addedBy, iconName: "person.fill", color: .gray)
                        }
                        VStack {
                            PartItemDetailFieldRow(title: "Supplier Contact", value: part.supplierContact, iconName: "phone.fill", color: tealColor)
                            PartItemDetailFieldRow(title: "Warranty Expiry", value: formattedDate(part.warrantyExpiry), iconName: "lock.shield.fill", color: mintColor)
                            PartItemDetailFieldRow(title: "Last Updated", value: formattedDate(part.lastUpdated), iconName: "clock.fill", color: indigoColor)
                        }
                    }
                }
                .padding(.horizontal)
                
                
                PartItemDetailGroupBlock(title: "Technical Details", iconName: "gearshape.fill") {
                    PartItemDetailFieldRow(title: "Manufacturer", value: part.manufacturer, iconName: "wrench.and.screwdriver.fill", color: .blue)
                    PartItemDetailFieldRow(title: "Model Compatibility", value: part.modelCompatibility, iconName: "car.fill", color: .orange)
                    PartItemDetailFieldRow(title: "Batch Number", value: part.batchNumber, iconName: "qrcode", color: .green)
                    PartItemDetailFieldRow(title: "Barcode", value: part.barcode, iconName: "barcode.viewfinder", color: .red)
                }
                .padding(.horizontal)
                
                PartItemDetailGroupBlock(title: "Internal Notes", iconName: "doc.text.fill") {
                    Text(part.notes.isEmpty ? "No internal notes provided." : part.notes)
                        .font(.callout)
                        .padding(.vertical, 5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)
                
                Spacer(minLength: 20)
            }
        }
        .navigationTitle("Part Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
