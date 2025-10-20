
import SwiftUI

@available(iOS 14.0, *)
struct PartItemListView: View {
    @EnvironmentObject var dataStore: OfflineDataStore
    @State private var searchText: String = ""
    @State private var showingAddView: Bool = false
    
    var filteredParts: [PartItem] {
        if searchText.isEmpty {
            return dataStore.parts
        } else {
            return dataStore.parts.filter { part in
                part.name.localizedCaseInsensitiveContains(searchText) ||
                part.partNumber.localizedCaseInsensitiveContains(searchText) ||
                part.supplierName.localizedCaseInsensitiveContains(searchText) ||
                part.category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        let partsToDelete = offsets.map { filteredParts[$0] }
        
        for part in partsToDelete {
            dataStore.deletePart(part)
        }
    }
    
    var body: some View {
        VStack {
            
            PartItemSearchBarView(searchText: $searchText)
            
            if filteredParts.isEmpty {
                PartItemNoDataView()
                Spacer()
            } else {
                List {
                    ForEach(filteredParts) { part in
                        NavigationLink(destination: PartItemDetailView(part: part)) {
                            PartItemListRowView(part: part)
                                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                                .background(Color.clear)
                        }
                    }.onDelete(perform: deleteItems)
                    .listRowBackground(Color.clear)
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle("Parts Inventory")
        .navigationBarItems(trailing:
                                Button(action: {
            showingAddView = true
        }) {
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundColor(Color.accentColor)
        }
        )
        .sheet(isPresented: $showingAddView) {
            PartItemAddView()
                .environmentObject(dataStore)
        }
    }
}

@available(iOS 14.0, *)
struct PartItemListRowView: View {
    let part: PartItem

    private var profitMargin: String {
        let margin = part.salePrice - part.costPrice
        return partItemCurrencyFormatter.string(from: NSNumber(value: margin)) ?? "\(margin)"
    }
    
    private var totalValue: String {
        let value = Double(part.quantityInStock) * part.salePrice
        return partItemCurrencyFormatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    Text(part.name)
                        .font(.headline)
                        .fontWeight(.heavy)
                        .foregroundColor(.primary)
                    
                    Text("\(part.partNumber) | \(part.category)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(partItemCurrencyFormatter.string(from: NSNumber(value: part.salePrice)) ?? "N/A")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.accentColor)
                    
                    Text(part.condition)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(part.condition == "New" ? Color.green.opacity(0.8) : Color.orange.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
            }
            .padding([.top, .horizontal])

            Divider()
                .padding(.horizontal)

            VStack(spacing: 8) {
                PartItemGridRow(icon1: "building.fill", title1: "Manuf.", value1: part.manufacturer,
                                icon2: "box.truck.fill", title2: "Supplier", value2: part.supplierName)

                PartItemGridRow(icon1: "square.stack.3d.up.fill", title1: "Stock", value1: "\(part.quantityInStock) in Stock",
                                icon2: "arrow.up.arrow.down.circle.fill", title2: "Min. Req.", value2: "Qty \(part.minimumRequired)")
                
                PartItemGridRow(icon1: "map.pin.wave.fill", title1: "Location", value1: part.locationRack,
                                icon2: "calendar.badge.exclamationmark", title2: "Warranty", value2: part.warrantyExpiry != nil ? partItemDateFormatter.string(from: part.warrantyExpiry!) : "N/A")

                PartItemGridRow(icon1: "dollarsign.square.fill", title1: "Cost Price", value1: partItemCurrencyFormatter.string(from: NSNumber(value: part.costPrice)) ?? "N/A",
                                icon2: "chart.line.uptrend.xyaxis", title2: "Profit Est.", value2: profitMargin)
            }
            .font(.caption)
            .padding(.horizontal)
            
            Divider()
                .padding(.horizontal)

            HStack {
                Text("Total Stock Value: **\(totalValue)**")
                    .foregroundColor(Color(red: 0.1, green: 0.5, blue: 0.1)) // Custom color for value
                Spacer()
                Text("Added By: \(part.addedBy)")
                Image(systemName: part.isAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(part.isAvailable ? .green : .red)
            }
            .font(.system(size: 11, weight: .semibold))
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(Color.accentColor.opacity(0.1))
        }
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.gray.opacity(0.3), radius: 5, x: 0, y: 3)
        .padding(.vertical, 4)
    }
}

@available(iOS 14.0, *)
struct PartItemGridRow: View {
    let icon1: String
    let title1: String
    let value1: String
    let icon2: String
    let title2: String
    let value2: String
    
    var body: some View {
        HStack {
            HStack(spacing: 4) {
                Image(systemName: icon1).foregroundColor(.blue)
                Text("**\(title1):** \(value1)")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 4) {
                Image(systemName: icon2).foregroundColor(.orange)
                Text("**\(title2):** \(value2)")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}


@available(iOS 14.0, *)
struct PartItemNoDataView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "archivebox.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)
            
            Text("Inventory Empty!")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("No part items match your search or have been added yet. Tap the '+' icon to begin adding new inventory.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.vertical, 50)
    }
}
