
import SwiftUI
import Combine

@available(iOS 14.0, *)
extension Date {
    func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }
    
    func formattedTime() -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordValidationError: Identifiable {
    let id = UUID()
    let message: String
}

@available(iOS 14.0, *)
struct IncomeRecordAddView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var dataStore: OfflineDataStore
    
    @State private var newRecord = IncomeRecord(
        id: UUID(), title: "", amount: 0, date: Date(), paymentMethod: "Cash",
        category: "Service Income", source: "", description: "", receivedBy: "",
        recordedBy: "", receiptNumber: "", referenceNumber: "", taxAmount: 0,
        discountAmount: 0, netAmount: 0, transactionType: "Credit",
        accountName: "Workshop Account", remarks: "", location: "", verified: false,
        depositDate: Date(), associatedProject: "", paymentStatus: "Paid",
        currency: "PKR", paymentReference: "", addedDate: Date(),
        updatedDate: Date(), notes: ""
    )
    
    @State private var errors: [IncomeRecordValidationError] = []
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    
                    IncomeRecordAddSectionHeaderView(title: "Income Details", iconName: "dollarsign.circle.fill")
                    IncomeRecordCoreDetailsSection(record: $newRecord)
                    
                    IncomeRecordAddSectionHeaderView(title: "Financial Breakdown", iconName: "chart.pie.fill")
                    IncomeRecordAmountsSection(record: $newRecord)
                    
                    IncomeRecordAddSectionHeaderView(title: "Payment & Tracking", iconName: "person.text.rectangle.fill")
                    IncomeRecordAdminSection(record: $newRecord)
                    
                    IncomeRecordAddSectionHeaderView(title: "Status & Remarks", iconName: "note.text")
                    IncomeRecordStatusNotesSection(record: $newRecord)
                    
                    IncomeRecordAddButton(action: saveRecord)
                }
                .padding()
            }
            .navigationTitle("Add New Income")
            .alert(isPresented: $showAlert) {
                if errors.isEmpty {
                    return Alert(
                        title: Text("Success 🎉"),
                        message: Text("New Income Record added successfully."),
                        dismissButton: .default(Text("OK")) {
                            self.presentationMode.wrappedValue.dismiss()
                        }
                    )
                } else {
                    return Alert(
                        title: Text("Validation Errors"),
                        message: Text(errors.map { $0.message }.joined(separator: "\n")),
                        dismissButton: .default(Text("Fix and Retry")) {
                            errors.removeAll()
                        }
                    )
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private func saveRecord() {
        errors.removeAll()
        validateFields()
        
        if errors.isEmpty {
            newRecord.netAmount = newRecord.amount - newRecord.discountAmount + newRecord.taxAmount
            newRecord.updatedDate = Date()
            newRecord.addedDate = Date()
            dataStore.addIncome(newRecord)
            showAlert = true
        } else {
            showAlert = true
        }
    }
    
    private func validateFields() {
        if newRecord.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.init(message: "Title cannot be empty."))
        }
        if newRecord.amount <= 0 {
            errors.append(.init(message: "Amount must be greater than zero."))
        }
        if newRecord.source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.init(message: "Source cannot be empty."))
        }
        if newRecord.receivedBy.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.init(message: "Received By cannot be empty."))
        }
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAddSectionHeaderView: View {
    let title: String
    let iconName: String
    
    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.blue)
                .font(.title3)
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.top, 10)
        .padding(.horizontal, 5)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAddFieldView: View {
    let title: String
    let iconName: String
    @Binding var text: String
    var isNumber: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
         
            
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(.gray)
                
                if isNumber {
                    TextField(title, text: $text)
                        .keyboardType(.decimalPad)
                } else {
                    TextField(title, text: $text)
                }
            }
            .padding(.top, 5)
            
            Divider()
                .background(Color.gray)
        }
        .padding(.horizontal, 5)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAddDatePickerView: View {
    let title: String
    let iconName: String
    @Binding var date: Date
    
    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.gray)
            
            Text(title)
                .foregroundColor(.secondary)
                .padding(.trailing, 10)
            
            Spacer()
            
            DatePicker("", selection: $date, displayedComponents: .date)
                .labelsHidden()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 5)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAddToggleView: View {
    let title: String
    let iconName: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.gray)
            Text(title)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 5)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAddButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Save Income Record")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .cornerRadius(15)
            .shadow(color: Color.green.opacity(0.4), radius: 10, x: 0, y: 5)
        }
        .padding(.top, 20)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordCoreDetailsSection: View {
    @Binding var record: IncomeRecord
    
    var body: some View {
        VStack(spacing: 15) {
            IncomeRecordAddFieldView(title: "Title", iconName: "tag.fill", text: $record.title)
            IncomeRecordAddFieldView(title: "Source", iconName: "building.2.fill", text: $record.source)
            IncomeRecordAddFieldView(title: "Category", iconName: "folder.fill", text: $record.category)
            IncomeRecordAddFieldView(title: "Associated Project", iconName: "hammer.fill", text: $record.associatedProject)
            IncomeRecordAddFieldView(title: "Description", iconName: "pencil.and.outline", text: $record.description)
            IncomeRecordAddDatePickerView(title: "Date", iconName: "calendar", date: $record.date)
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 3)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAmountsSection: View {
    @Binding var record: IncomeRecord
    
    private func binding(for doubleValue: Binding<Double>) -> Binding<String> {
        return Binding<String>(
            get: { String(format: "%.2f", doubleValue.wrappedValue) },
            set: {
                if let value = Double($0) {
                    doubleValue.wrappedValue = value
                } else if $0.isEmpty {
                    doubleValue.wrappedValue = 0
                }
            }
        )
    }
    
    var body: some View {
        VStack(spacing: 15) {
            IncomeRecordAddFieldView(title: "Gross Amount", iconName: "dollarsign.square.fill", text: binding(for: $record.amount), isNumber: true)
            IncomeRecordAddFieldView(title: "Tax Amount", iconName: "percent", text: binding(for: $record.taxAmount), isNumber: true)
            IncomeRecordAddFieldView(title: "Discount Amount", iconName: "minus.circle.fill", text: binding(for: $record.discountAmount), isNumber: true)
            IncomeRecordAddFieldView(title: "Net Amount (Calculated)", iconName: "sum", text: binding(for: $record.netAmount), isNumber: true)
                .disabled(true)
            IncomeRecordAddFieldView(title: "Currency", iconName: "creditcard.fill", text: $record.currency)
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 3)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordAdminSection: View {
    @Binding var record: IncomeRecord
    
    var body: some View {
        VStack(spacing: 15) {
            IncomeRecordAddFieldView(title: "Payment Method", iconName: "creditcard", text: $record.paymentMethod)
            IncomeRecordAddFieldView(title: "Received By", iconName: "person.badge.shield.fill", text: $record.receivedBy)
            IncomeRecordAddFieldView(title: "Recorded By", iconName: "figure.walk", text: $record.recordedBy)
            IncomeRecordAddFieldView(title: "Receipt Number", iconName: "number.square.fill", text: $record.receiptNumber)
            IncomeRecordAddFieldView(title: "Reference Number", iconName: "textformat.123", text: $record.referenceNumber)
            IncomeRecordAddFieldView(title: "Payment Reference", iconName: "text.magnifyingglass", text: $record.paymentReference)
            IncomeRecordAddFieldView(title: "Account Name", iconName: "banknote.fill", text: $record.accountName)
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 3)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordStatusNotesSection: View {
    @Binding var record: IncomeRecord
    
    var body: some View {
        VStack(spacing: 15) {
            IncomeRecordAddToggleView(title: "Verified", iconName: "checkmark.shield.fill", isOn: $record.verified)
            IncomeRecordAddFieldView(title: "Payment Status", iconName: "hand.raised.fill", text: $record.paymentStatus)
            IncomeRecordAddFieldView(title: "Transaction Type", iconName: "arrow.up.arrow.down.circle.fill", text: $record.transactionType)
            IncomeRecordAddFieldView(title: "Location", iconName: "mappin.and.ellipse", text: $record.location)
            IncomeRecordAddFieldView(title: "Remarks", iconName: "note.text.badge.plus", text: $record.remarks)
            IncomeRecordAddFieldView(title: "Notes", iconName: "doc.text.fill", text: $record.notes)
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 3)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordListView: View {
    @EnvironmentObject var dataStore: OfflineDataStore
    @State private var isShowingAddView = false
    @State private var searchText = ""
    
    var filteredRecords: [IncomeRecord] {
        if searchText.isEmpty {
            return dataStore.incomes
        } else {
            return dataStore.incomes.filter { record in
                record.title.localizedCaseInsensitiveContains(searchText) ||
                record.source.localizedCaseInsensitiveContains(searchText) ||
                record.receivedBy.localizedCaseInsensitiveContains(searchText) ||
                String(record.netAmount).contains(searchText)
            }
        }
    }
    
    var body: some View {
            VStack {
                IncomeRecordSearchBarView(searchText: $searchText)
                    .padding([.top, .horizontal])
                
                if filteredRecords.isEmpty {
                    IncomeRecordNoDataView(isSearching: !searchText.isEmpty)
                } else {
                    List {
                        ForEach(filteredRecords) { record in
                            NavigationLink(destination: IncomeRecordDetailView(record: record)) {
                                IncomeRecordListRowView(record: record)
                            }
                        }
                        .onDelete(perform: deleteRecord)
                        .listRowInsets(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Income Records 💰")
            .navigationBarItems(trailing:
                Button(action: { isShowingAddView = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                        .foregroundColor(.green)
                }
            )
            .sheet(isPresented: $isShowingAddView) {
                IncomeRecordAddView().environmentObject(dataStore)
            }
        
    }
    
    private func deleteRecord(at offsets: IndexSet) {
        offsets.map { filteredRecords[$0] }.forEach(dataStore.deleteIncome)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordSearchBarView: View {
    @Binding var searchText: String
    @State private var isEditing = false
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search by Title, Source, or Amount", text: $searchText, onEditingChanged: { isEditing in
                withAnimation {
                    self.isEditing = isEditing
                }
            })
            .padding(7)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            
            if isEditing {
                Button(action: {
                    searchText = ""
                    withAnimation {
                        isEditing = false
                    }
                    UIApplication.shared.endEditing()
                }) {
                    Text("Cancel")
                }
                .transition(.move(edge: .trailing))
            }
        }
    }
}

@available(iOS 14.0, *)
extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordListRowView: View {
    let record: IncomeRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    Text(record.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("Ref: \(record.referenceNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(String(format: "%.2f %@", record.netAmount, record.currency))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.green)
                    
                    Text(record.date.formattedDate())
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
            }
            
            Divider()
            
            VStack(spacing: 5) {
                Group {
                    IncomeRecordListDetailRow(icon: "person.fill", label: "Received By", value: record.receivedBy)
                    IncomeRecordListDetailRow(icon: "briefcase.fill", label: "Project", value: record.associatedProject)
                    IncomeRecordListDetailRow(icon: "building.2.fill", label: "Source", value: record.source)
                    IncomeRecordListDetailRow(icon: "mappin.fill", label: "Location", value: record.location)
                    IncomeRecordListDetailRow(icon: "creditcard.fill", label: "Method", value: record.paymentMethod)
                    IncomeRecordListDetailRow(icon: "checkmark.shield.fill", label: "Status", value: record.paymentStatus)
                    IncomeRecordListDetailRow(icon: "arrow.up.arrow.down.circle.fill", label: "Type", value: record.transactionType)
                    IncomeRecordListDetailRow(icon: "tag.circle.fill", label: "Category", value: record.category)
                    IncomeRecordListDetailRow(icon: "doc.on.clipboard.fill", label: "Receipt No", value: record.receiptNumber)
                    IncomeRecordListDetailRow(icon: "banknote.fill", label: "Account", value: record.accountName)
                }
                Group {
                    IncomeRecordListDetailRow(icon: "calendar.badge.plus", label: "Deposit", value: record.depositDate?.formattedDate() ?? "N/A")
                    IncomeRecordListDetailRow(icon: "minus.circle", label: "Discount", value: String(format: "%.2f %@", record.discountAmount, record.currency))
                    IncomeRecordListDetailRow(icon: "percent", label: "Tax", value: String(format: "%.2f %@", record.taxAmount, record.currency))
                    IncomeRecordListDetailRow(icon: "person.text.rectangle.fill", label: "Recorded By", value: record.recordedBy)
                    IncomeRecordListDetailRow(icon: "text.magnifyingglass", label: "Pmt Ref", value: record.paymentReference)
                    IncomeRecordListDetailRow(icon: "doc.text.fill", label: "Notes", value: record.notes.prefix(20) + (record.notes.count > 20 ? "..." : ""))
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordListDetailRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .frame(width: 20)
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(value)
                .font(.caption)
                .fontWeight(.bold)
                .lineLimit(1)
        }
    }
}

@available(iOS 14.0, *)
struct IncomeRecordNoDataView: View {
    let isSearching: Bool
    
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: isSearching ? "tray.fill" : "archivebox.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(.gray)
                .opacity(0.6)
            
            Text(isSearching ? "No Matching Records" : "No Income Records Yet")
                .font(.title2)
                .fontWeight(.medium)
            
            Text(isSearching ? "Try adjusting your search query." : "Tap the '+' button to add your first income entry.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(50)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordDetailView: View {
    let record: IncomeRecord
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                
                IncomeRecordDetailHeaderBlock(record: record)
                
                VStack(spacing: 20) {
                    IncomeRecordDetailGroup(title: "Source & Category", iconName: "building.2.fill") {
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Source", value1: record.source, icon1: "building.fill",
                            label2: "Category", value2: record.category, icon2: "tag.fill"
                        )
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Project", value1: record.associatedProject, icon1: "hammer.fill",
                            label2: "Location", value2: record.location, icon2: "mappin.fill"
                        )
                        IncomeRecordDetailFieldRow(label: "Title", value: record.title, icon: "textformat.abc")
                    }
                    
                    IncomeRecordDetailGroup(title: "Payment Tracking", iconName: "creditcard.fill") {
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Method", value1: record.paymentMethod, icon1: "creditcard",
                            label2: "Status", value2: record.paymentStatus, icon2: "hand.raised.fill"
                        )
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Receipt Number", value1: record.receiptNumber, icon1: "doc.text.fill",
                            label2: "Reference Number", value2: record.referenceNumber, icon2: "textformat.123"
                        )
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Account Name", value1: record.accountName, icon1: "banknote.fill",
                            label2: "Transaction Type", value2: record.transactionType, icon2: "arrow.up.arrow.down.circle.fill"
                        )
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Received By", value1: record.receivedBy, icon1: "person.badge.shield.fill",
                            label2: "Recorded By", value2: record.recordedBy, icon2: "figure.walk"
                        )
                        IncomeRecordDetailFieldRow(label: "Payment Reference", value: record.paymentReference, icon: "text.magnifyingglass")
                    }
                }
                
                IncomeRecordDetailGroup(title: "Financial Breakdown", iconName: "chart.bar.fill") {
                    IncomeRecordDetailTwoColumnRow(
                        label1: "Gross Amount", value1: String(format: "%.2f %@", record.amount, record.currency), icon1: "dollarsign.square",
                        label2: "Tax Amount", value2: String(format: "%.2f %@", record.taxAmount, record.currency), icon2: "percent"
                    )
                    IncomeRecordDetailTwoColumnRow(
                        label1: "Discount Amount", value1: String(format: "%.2f %@", record.discountAmount, record.currency), icon1: "minus.circle.fill",
                        label2: "Net Amount", value2: String(format: "%.2f %@", record.netAmount, record.currency), icon2: "checkmark.circle.fill",
                        value2Color: .green
                    )
                    IncomeRecordDetailFieldRow(label: "Currency", value: record.currency, icon: "creditcard.circle.fill")
                }
                
                IncomeRecordDetailGroup(title: "Description & Notes", iconName: "note.text") {
                    IncomeRecordDetailMultilineRow(label: "Description", value: record.description)
                    IncomeRecordDetailMultilineRow(label: "Remarks", value: record.remarks)
                    IncomeRecordDetailMultilineRow(label: "Notes", value: record.notes)
                }
                
                IncomeRecordDetailGroup(title: "Dates & Audit", iconName: "calendar") {
                    VStack{
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Date", value1: record.date.formattedDate(), icon1: "calendar.day.timeline.leading",
                            label2: "Deposit Date", value2: record.depositDate?.formattedDate() ?? "N/A", icon2: "calendar.badge.plus"
                        )
                        IncomeRecordDetailTwoColumnRow(
                            label1: "Added Date", value1: record.addedDate.formattedDate(), icon1: "plus.circle.fill",
                            label2: "Last Updated", value2: record.updatedDate.formattedDate(), icon2: "arrow.clockwise.circle.fill"
                        )
                        IncomeRecordDetailFieldRow(label: "Verified", value: record.verified ? "Yes" : "No", icon: "checkmark.shield.fill", valueColor: record.verified ? .green : .red)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(record.title)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordDetailHeaderBlock: View {
    let record: IncomeRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(record.title)
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.blue)
                Spacer()
                Image(systemName: "banknote.fill")
                    .font(.largeTitle)
                    .foregroundColor(.blue)
            }
            
            Text(String(format: "Net Income: %.2f %@", record.netAmount, record.currency))
                .font(.title)
                .fontWeight(.semibold)
                .foregroundColor(.green)
            
            Text("Recorded on \(record.date.formattedDate())")
                .font(.callout)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(15)
        .shadow(radius: 3)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordDetailGroup<Content: View>: View {
    let title: String
    let iconName: String
    let content: Content
    
    init(title: String, iconName: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.iconName = iconName
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(.orange)
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            .padding(.bottom, 5)
            
            VStack(spacing: 12) {
                content
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordDetailFieldRow: View {
    let label: String
    let value: String
    let icon: String
    var valueColor: Color = .primary
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 20)
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
        }
    }
}

@available(iOS 14.0, *)
struct IncomeRecordDetailTwoColumnRow: View {
    let label1: String
    let value1: String
    let icon1: String
    let label2: String
    let value2: String
    let icon2: String
    var value1Color: Color = .primary
    var value2Color: Color = .primary
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                IncomeRecordDetailFieldRow(label: label1, value: value1, icon: icon1, valueColor: value1Color)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 30)
            
            VStack(alignment: .leading) {
                IncomeRecordDetailFieldRow(label: label2, value: value2, icon: icon2, valueColor: value2Color)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

@available(iOS 14.0, *)
struct IncomeRecordDetailMultilineRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.headline)
                .foregroundColor(.orange)
            Text(value.isEmpty ? "N/A" : value)
                .font(.body)
                .foregroundColor(.primary)
                .padding(.leading, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 5)
    }
}

@available(iOS 14.0, *)
struct IncomeRecordFeatureRoot: View {
    @StateObject var dataStore = OfflineDataStore()
    
    var body: some View {
        IncomeRecordListView()
            .environmentObject(dataStore)
    }
}
