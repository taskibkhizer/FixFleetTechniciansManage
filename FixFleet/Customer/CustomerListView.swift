
import SwiftUI


@available(iOS 14.0, *)
struct CustomerListView: View {
    @EnvironmentObject var store: OfflineDataStore
    @State private var searchText: String = ""
    @State private var showingAddView = false

    private var filteredCustomers: [Customer] {
        if searchText.isEmpty {
            return store.customers
        } else {
            return store.customers.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.phoneNumber.localizedCaseInsensitiveContains(searchText) ||
                $0.vehicleNumber.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
            VStack(spacing: 0) {
                CustomerSearchBarView(searchText: $searchText)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 5)

                if filteredCustomers.isEmpty {
                    CustomerNoDataView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredCustomers) { customer in
                                NavigationLink(destination: CustomerDetailView(customer: customer)) {
                                    CustomerListRowView(customer: customer) {
                                        store.deleteCustomer(customer)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.top, 8)
                        .padding(.horizontal)
                    }
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("Customers")
            .navigationBarItems(
                trailing:
                    Button(action: { showingAddView = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
            )
            .sheet(isPresented: $showingAddView) {
                CustomerAddView(isPresented: $showingAddView)
                    .environmentObject(store)
            }
        
    }
}

@available(iOS 14.0, *)
struct CustomerListRowView: View {
    let customer: Customer
    let onDelete: () -> Void
    
    @State private var offset: CGFloat = 0
    @State private var isSwiped: Bool = false
    private let deleteButtonWidth: CGFloat = 80

    var body: some View {
        ZStack {
            HStack {
                Spacer()
                Button(action: onDelete) {
                    Image(systemName: "trash.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                .frame(width: deleteButtonWidth, height: .infinity)
                .background(Color.red)
            }

            contentView
                .background(Color(UIColor.systemBackground))
                .cornerRadius(12)
                .offset(x: offset)
                .gesture(
                    DragGesture()
                        .onChanged { gesture in
                            if gesture.translation.width < 0 {
                                self.offset = gesture.translation.width
                            }
                        }
                        .onEnded { gesture in
                            withAnimation {
                                if gesture.translation.width < -deleteButtonWidth {
                                    self.offset = -deleteButtonWidth
                                    self.isSwiped = true
                                } else {
                                    self.offset = 0
                                    self.isSwiped = false
                                }
                            }
                        }
                )
        }
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }

    private var contentView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.crop.circle.fill")
                    .font(.largeTitle)
                    .foregroundColor(.blue)
                VStack(alignment: .leading) {
                    Text(customer.name)
                        .font(.headline)
                        .fontWeight(.bold)
                    Text(customer.accountStatus)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(statusColor(customer.accountStatus))
                        .clipShape(Capsule())
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    CustomerInfoRow(icon: "car.fill", text: "\(customer.vehicleMake) \(customer.vehicleModel) (\(String(customer.vehicleYear)))")
                    Spacer()
                    Text(customer.vehicleNumber)
                        .font(.system(size: 12, design: .monospaced)) 
                        .padding(5)
                        .background(Color(UIColor.systemGray4))
                        .cornerRadius(5)

                }
                CustomerInfoRow(icon: "lock.shield.fill", text: "Lock: \(customer.preferredLockType)")
                
                HStack {
                    CustomerInfoRow(icon: "mappin.and.ellipse", text: "\(customer.city), \(customer.postalCode)")
                    Spacer()
                    CustomerInfoRow(icon: "paperplane.fill", text: customer.country)
                }
            }

            Divider()

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    CustomerInfoRow(icon: "phone.fill", text: customer.phoneNumber)
                    CustomerInfoRow(icon: "at", text: customer.email)
                    CustomerInfoRow(icon: "person.2.fill", text: "Referred by: \(customer.referredBy.isEmpty ? "N/A" : customer.referredBy)")
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    CustomerInfoRow(icon: "dollarsign.circle.fill", text: String(format: "PKR %.0f", customer.totalSpent), isSymbol: true)
                    CustomerInfoRow(icon: "star.fill", text: "\(customer.loyaltyPoints) pts", isSymbol: true)
                    CustomerInfoRow(icon: "wrench.and.screwdriver.fill", text: "\(customer.totalVisits) visits", isSymbol: true)
                }
            }
            
            Divider()
            
            HStack {
                if customer.hasWarranty {
                    Label("Warranty", systemImage: "checkmark.seal.fill").foregroundColor(.green)
                }
                Spacer()
                if customer.reminderPreference {
                    Label("Reminders On", systemImage: "bell.badge.fill").foregroundColor(Color(red: 0.5, green: 0.3, blue: 0.8))
                }
                 Spacer()
                Text("Last Service: \(customer.lastServiceDate ?? Date(), formatter: itemFormatter)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .font(.caption)


        }
        .padding()
    }

    private func statusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "active": return .green
        case "inactive": return .gray
        case "suspended": return .orange
        default: return Color(UIColor.systemBlue)
        }
    }
    
    private struct CustomerInfoRow: View {
        let icon: String
        let text: String
        var isSymbol: Bool = false

        var body: some View {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(isSymbol ? .subheadline : .caption)
                    .foregroundColor(.accentColor)
                    .frame(width: 20)
                Text(text)
                    .font(isSymbol ? .subheadline : .caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
    }
    
    private let itemFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()
}

@available(iOS 14.0, *)
struct CustomerSearchBarView: View {
    @Binding var searchText: String
    @State private var isEditing: Bool = false
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search by name, phone, vehicle...", text: $searchText) { isEditing in
                    withAnimation { self.isEditing = isEditing }
                } onCommit: {
                    self.isEditing = false
                }
                .foregroundColor(.primary)
                .disableAutocorrection(true)

                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(UIColor.systemGray6))
            .cornerRadius(10)
            .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 1)
            
            if isEditing {
                 Button("Cancel") {
                     searchText = ""
                     isEditing = false
                     UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                 }
                 .padding(.leading, 5)
                 .transition(.move(edge: .trailing).combined(with: .opacity))
             }
        }
    }
}

@available(iOS 14.0, *)
struct CustomerNoDataView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3.sequence.fill")
                .font(.system(size: 80))
                .foregroundColor(Color(UIColor.systemGray3))
            
            Text("No Customers Found")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text("Tap the '+' button to add a new customer and get started.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}



