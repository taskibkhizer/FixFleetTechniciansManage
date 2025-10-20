import SwiftUI


@available(iOS 14.0, *)
struct DashboardView: View {
    
    @StateObject private var dataStore = OfflineDataStore()
    
    struct DashboardItem: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
        let color: Color
        let destination: AnyView
    }
    
    private var primaryItems: [DashboardItem] {
        [
            DashboardItem(
                title: "Repair Jobs",
                icon: "wrench.and.screwdriver.fill",
                color: Color.blue,
                destination: AnyView(RepairJobListView().environmentObject(dataStore))
            ),
            DashboardItem(
                title: "Appointments",
                icon: "calendar.badge.clock",
                color: Color.orange,
                destination: AnyView(AppointmentListView().environmentObject(dataStore))
            ),
            DashboardItem(
                title: "Customers",
                icon: "person.3.fill",
                color: Color.green,
                destination: AnyView(CustomerListView().environmentObject(dataStore))
            )
        ]
    }
    
    private var secondaryItems: [DashboardItem] {
        [
            DashboardItem(
                title: "Parts & Inventory",
                icon: "shippingbox.fill",
                color: Color(.systemIndigo),
                destination: AnyView(PartItemListView().environmentObject(dataStore))
            ),
            DashboardItem(
                title: "Team Members",
                icon: "person.crop.circle.badge.checkmark",
                color:  Color(.systemTeal),
                destination: AnyView(TeamMemberListView().environmentObject(dataStore))
            ),
            DashboardItem(
                title: "Income Record",
                icon: "creditcard.fill",
                color: Color.pink,
                destination: AnyView(IncomeRecordListView().environmentObject(dataStore))
            )
        ]
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("🔧 FixFleet")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Quick Access & Management Dashboard")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    
                    VStack(alignment: .leading) {
                        Text("Key Operations")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.bottom, 5)
                        
                        // Use a ForEach to generate the list of cards
                        // grouped together with a slight inset background, similar to a List in grouped style
                        VStack(spacing: 0) {
                            ForEach(primaryItems) { item in
                                RedesignedDashboardCard(
                                    title: item.title,
                                    icon: item.icon,
                                    color: item.color,
                                    destination: item.destination
                                )
                                // Add a separator after each item except the last one
                                if item.id != primaryItems.last?.id {
                                    Divider().padding(.leading, 60)
                                }
                            }
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
                    }
                    
                    // --- Inventory & Admin Section ---
                    
                    VStack(alignment: .leading) {
                        Text("Inventory & Admin")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.bottom, 5)

                        VStack(spacing: 0) {
                            ForEach(secondaryItems) { item in
                                RedesignedDashboardCard(
                                    title: item.title,
                                    icon: item.icon,
                                    color: item.color,
                                    destination: item.destination
                                )
                                if item.id != secondaryItems.last?.id {
                                    Divider().padding(.leading, 60)
                                }
                            }
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
                    }

                    Spacer()
                }
                .navigationBarHidden(true)
            }
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
        }
    }
}

// ---

// MARK: - Redesigned Dashboard Card View

@available(iOS 14.0, *)
struct RedesignedDashboardCard: View {
    let title: String
    let icon: String
    let color: Color
    let destination: AnyView
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title2)
                    .frame(width: 30, height: 30)
                    .foregroundColor(color)
                    .padding(8)
                    .background(color.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.secondary.opacity(0.6))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 20)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}
