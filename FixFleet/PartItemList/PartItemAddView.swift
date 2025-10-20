

import SwiftUI
import Foundation

@available(iOS 14.0, *)
struct PartItemAddView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var dataStore: OfflineDataStore

    @State private var name: String = ""
    @State private var partNumber: String = ""
    @State private var category: String = "Lock System"
    @State private var manufacturer: String = ""
    @State private var modelCompatibility: String = ""
    @State private var quantityInStock: String = ""
    @State private var reorderLevel: String = ""
    @State private var reorderQuantity: String = ""
    @State private var unitPrice: String = ""
    @State private var supplierName: String = ""
    @State private var supplierContact: String = ""
    @State private var locationRack: String = ""
    @State private var purchaseDate: Date = Date()
    @State private var warrantyExpiry: Date = Calendar.current.date(byAdding: .year, value: 1, to: Date())!
    @State private var notes: String = ""
    @State private var batchNumber: String = ""
    @State private var barcode: String = ""
    @State private var condition: String = "New"
    @State private var addedBy: String = ""
    @State private var lastUpdated: Date = Date()
    @State private var isAvailable: Bool = true
    @State private var minimumRequired: String = ""
    @State private var costPrice: String = ""
    @State private var markupPercentage: String = ""
    @State private var salePrice: String = ""
    @State private var partDescription: String = ""
        
    @State private var showingAlert = false
    @State private var alertMessage = ""

    let conditionOptions = ["New", "Used", "Refurbished"]
    let categoryOptions = ["Lock System", "Ignition", "Tools", "Other"]

    private func validateAndSave() {
        var errors: [String] = []

        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Part Name is required.")
        }
        if partNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Part Number is required.")
        }

        let requiredNumericFields = [
            (quantityInStock, "Quantity in Stock"), (reorderLevel, "Reorder Level"),
            (reorderQuantity, "Reorder Quantity"), (unitPrice, "Unit Price"),
            (minimumRequired, "Minimum Required"), (costPrice, "Cost Price"),
            (markupPercentage, "Markup Percentage"), (salePrice, "Sale Price"),
        ]

        for (field, name) in requiredNumericFields {
            if let _ = Double(field) {
            } else {
                errors.append("\(name) must be a valid number.")
            }
        }
        
        if errors.isEmpty {
            let newPart = PartItem(
                id: UUID(),
                name: name,
                partNumber: partNumber,
                category: category,
                manufacturer: manufacturer,
                modelCompatibility: modelCompatibility,
                quantityInStock: Int(quantityInStock) ?? 0,
                reorderLevel: Int(reorderLevel) ?? 0,
                reorderQuantity: Int(reorderQuantity) ?? 0,
                unitPrice: Double(unitPrice) ?? 0.0,
                supplierName: supplierName,
                supplierContact: supplierContact,
                locationRack: locationRack,
                purchaseDate: purchaseDate,
                warrantyExpiry: warrantyExpiry,
                notes: notes,
                batchNumber: batchNumber,
                barcode: barcode,
                condition: condition,
                addedBy: addedBy,
                lastUpdated: Date(),
                isAvailable: isAvailable,
                minimumRequired: Int(minimumRequired) ?? 0,
                costPrice: Double(costPrice) ?? 0.0,
                markupPercentage: Double(markupPercentage) ?? 0.0,
                salePrice: Double(salePrice) ?? 0.0,
                partDescription: partDescription,
            )

            dataStore.addPart(newPart)
            alertMessage = "✅ Success: \(name) has been added to inventory."
            showingAlert = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                presentationMode.wrappedValue.dismiss()
            }
            
        } else {
            alertMessage = "⚠️ Please correct the following errors:\n\n" + errors.joined(separator: "\n• ")
            showingAlert = true
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    
                    PartItemAddSectionHeaderView(title: "Part Identification", iconName: "tag.circle.fill")
                    
                    VStack(spacing: 15) {
                        HStack {
                            PartItemAddFieldView(text: $name, placeholder: "Part Name", iconName: "cube.box.fill")
                            PartItemAddFieldView(text: $partNumber, placeholder: "Part Number", iconName: "number.square.fill")
                        }
                        
                        PartItemAddPickerView(selection: $category, title: "Category", iconName: "folder.fill", options: categoryOptions)
                        
                        PartItemAddFieldView(text: $manufacturer, placeholder: "Manufacturer", iconName: "wrench.and.screwdriver.fill")
                        
                        PartItemAddFieldView(text: $modelCompatibility, placeholder: "Model Compatibility", iconName: "car.fill")
                        
                        PartItemAddPickerView(selection: $condition, title: "Condition", iconName: "list.bullet.clipboard.fill", options: conditionOptions)
                    }
                    .padding(.horizontal)
                    
                    
                    PartItemAddSectionHeaderView(title: "Inventory & Stock", iconName: "tray.full.fill")
                    
                    VStack(spacing: 15) {
                        HStack {
                            PartItemAddFieldView(text: $quantityInStock, placeholder: "Qty. in Stock", iconName: "bag.fill", isNumber: true)
                            PartItemAddFieldView(text: $minimumRequired, placeholder: "Min. Required", iconName: "exclamationmark.triangle.fill", isNumber: true)
                        }
                        HStack {
                            PartItemAddFieldView(text: $reorderLevel, placeholder: "Reorder Level", iconName: "arrow.up.bin.fill", isNumber: true)
                            PartItemAddFieldView(text: $reorderQuantity, placeholder: "Reorder Qty", iconName: "arrow.down.bin.fill", isNumber: true)
                        }
                        
                        PartItemAddFieldView(text: $locationRack, placeholder: "Location/Rack", iconName: "map.pin.wave.fill")
                        
                        PartItemAddToggleView(isOn: $isAvailable, title: "Is Available for Use", iconName: "checkmark.shield.fill")
                        
                        HStack {
                            PartItemAddFieldView(text: $batchNumber, placeholder: "Batch Number", iconName: "qrcode")
                            PartItemAddFieldView(text: $barcode, placeholder: "Barcode", iconName: "barcode.viewfinder")
                        }
                    }
                    .padding(.horizontal)
                    
                    
                    PartItemAddSectionHeaderView(title: "Pricing & Supply", iconName: "dollarsign.circle.fill")
                    
                    VStack(spacing: 15) {
                        HStack {
                            PartItemAddFieldView(text: $costPrice, placeholder: "Cost Price (PKR)", iconName: "creditcard.fill", isNumber: true)
                            PartItemAddFieldView(text: $markupPercentage, placeholder: "Markup %", iconName: "percent", isNumber: true)
                        }
                        HStack {
                            PartItemAddFieldView(text: $unitPrice, placeholder: "Unit Price (PKR)", iconName: "chart.bar.fill", isNumber: true)
                            PartItemAddFieldView(text: $salePrice, placeholder: "Sale Price (PKR)", iconName: "banknote.fill", isNumber: true)
                        }
                        
                        PartItemAddFieldView(text: $supplierName, placeholder: "Supplier Name", iconName: "person.2.fill")
                        PartItemAddFieldView(text: $supplierContact, placeholder: "Supplier Contact", iconName: "phone.fill", isNumber: true)
                        
                        HStack {
                            PartItemAddDatePickerView(date: $purchaseDate, title: "Purchase Date", iconName: "calendar.badge.plus")
                            PartItemAddDatePickerView(date: $warrantyExpiry, title: "Warranty Expiry", iconName: "calendar.badge.exclamationmark")
                        }
                    }
                    .padding(.horizontal)
                    
                    
                    PartItemAddSectionHeaderView(title: "Other Details", iconName: "info.circle.fill")
                    
                    VStack(spacing: 15) {
                        PartItemAddFieldView(text: $addedBy, placeholder: "Added By", iconName: "person.fill")
                        
                        PartItemAddFieldView(text: $partDescription, placeholder: "Part Description", iconName: "note.text", isMultiline: true)
                        
                        PartItemAddFieldView(text: $notes, placeholder: "Internal Notes", iconName: "doc.text", isMultiline: true)
                    }
                    .padding(.horizontal)
                    
                    
                    Button(action: validateAndSave) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Save New Part Item")
                                .fontWeight(.bold)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: Color.accentColor.opacity(0.3), radius: 5, x: 0, y: 5)
                    }
                    .padding()
                    
                }.padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("Add New Part")
            .alert(isPresented: $showingAlert) {
                Alert(title: Text("Form Status"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

let partItemDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .none
    return formatter
}()

let partItemCurrencyFormatter: NumberFormatter = {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencySymbol = "PKR "
    formatter.maximumFractionDigits = 0
    return formatter
}()

@available(iOS 14.0, *)
struct PartItemAddFieldView: View {
    @Binding var text: String
    let placeholder: String
    let iconName: String
    var isNumber: Bool = false
    var isMultiline: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(Color.accentColor)
                    .frame(width: 20)

                Text(placeholder)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                    .opacity(text.isEmpty ? 0 : 1)
                    .animation(.easeOut(duration: 0.15), value: text.isEmpty)

                Spacer()
            }
            .padding(.horizontal, 8)

            if isMultiline {
                TextEditor(text: $text)
                    .frame(height: 80)
                    .autocapitalization(.words)
                    .disableAutocorrection(true)
            } else {
                TextField(text.isEmpty ? placeholder : "", text: $text)
                    .keyboardType(isNumber ? .numberPad : .default)
                    .autocapitalization(.words)
                    .disableAutocorrection(true)
            }

            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.systemGray3))
        }
        .padding(.top, 5)
    }
}

@available(iOS 14.0, *)
struct PartItemAddDatePickerView: View {
    @Binding var date: Date
    let title: String
    let iconName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(Color.accentColor)
                    .frame(width: 20)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                Spacer()
            }

            DatePicker("", selection: $date, displayedComponents: .date)
                .labelsHidden()
                .datePickerStyle(CompactDatePickerStyle())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 8)

            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.systemGray3))
        }
        .padding(.vertical, 5)
    }
}

@available(iOS 14.0, *)
struct PartItemAddPickerView: View {
    @Binding var selection: String
    let title: String
    let iconName: String
    let options: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(Color.accentColor)
                    .frame(width: 20)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                Spacer()
            }
            .padding(.horizontal, 8)

            Picker("", selection: $selection) {
                ForEach(options, id: \.self) {
                    Text($0)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.systemGray3))
        }
        .padding(.vertical, 5)
    }
}

@available(iOS 14.0, *)
struct PartItemAddToggleView: View {
    @Binding var isOn: Bool
    let title: String
    let iconName: String

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(Color.accentColor)
                .frame(width: 20)
            Text(title)
                .font(.subheadline)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

@available(iOS 14.0, *)
struct PartItemAddSectionHeaderView: View {
    let title: String
    let iconName: String

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.white)
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.vertical, 10)
        .padding(.horizontal)
        .background(Color.accentColor.opacity(0.8))
        .cornerRadius(10)
    }
}



@available(iOS 14.0, *)
struct PartItemSearchBarView: View {
    @Binding var searchText: String
    @State private var isEditing = false

    var body: some View {
        HStack {
            TextField("Search by Name, Number, or Supplier...", text: $searchText)
                .padding(8)
                .padding(.horizontal, isEditing ? 28 : 2)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .overlay(
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 8)

                        if isEditing {
                            Button(action: {
                                self.searchText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                                    .padding(.trailing, 8)
                            }
                        }
                    }
                )
                .onTapGesture {
                    self.isEditing = true
                }
                .animation(.default, value: isEditing)
            
            if isEditing {
                Button("Cancel") {
                    self.isEditing = false
                    self.searchText = ""
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .transition(.move(edge: .trailing))
                .animation(.default, value: isEditing)
            }
        }
        .padding(.horizontal)
    }
}




@available(iOS 14.0, *)
struct PartItemDetailFieldRow: View {
    let title: String
    let value: String
    let iconName: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(color)
                .frame(width: 20)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
    }
}

@available(iOS 14.0, *)
struct PartItemDetailGroupBlock<Content: View>: View {
    let title: String
    let iconName: String
    let content: Content

    init(title: String, iconName: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.iconName = iconName
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(.white)
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(.vertical, 8)
            .padding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.accentColor)
            .cornerRadius(10, corners: [.topLeft, .topRight])

            VStack(spacing: 5) {
                content
                    .padding(.horizontal)
            }
            .padding(.bottom, 10)
            .background(Color(.systemGray6))
            .cornerRadius(10, corners: [.bottomLeft, .bottomRight])
        }
    }
}


extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
