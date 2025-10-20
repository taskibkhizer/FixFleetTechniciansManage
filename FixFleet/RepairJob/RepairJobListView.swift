
import SwiftUI
import Combine


@available(iOS 14.0, *)
extension Date {
    var shortDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: self)
    }

    var shortTimeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

@available(iOS 14.0, *)
extension Double {
    var currencyString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "PKR "
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

@available(iOS 14.0, *)
extension Int {
    var ratingString: String {
        return String(repeating: "★", count: self)
    }
}

@available(iOS 14.0, *)
extension Color {
    static let repairJobAccent = Color(red: 0.1, green: 0.4, blue: 0.8)
    static let repairJobBackground = Color(.systemGroupedBackground)
    static let customPurple = Color(red: 0.5, green: 0.1, blue: 0.7)
    static let customCyan = Color(red: 0.0, green: 0.7, blue: 0.7)
}

@available(iOS 14.0, *)
let RepairJobAccentColor = Color.repairJobAccent

@available(iOS 14.0, *)
let RepairJobBackgroundColor = Color.repairJobBackground

@available(iOS 14.0, *)
struct RepairJobListView: View {
    @EnvironmentObject var dataStore: OfflineDataStore
    @State private var searchText: String = ""
    @State private var showingAddView = false
    
    var filteredJobs: [RepairJob] {
        if searchText.isEmpty {
            return dataStore.repairJobs
        } else {
            return dataStore.repairJobs.filter { job in
                job.jobTitle.localizedCaseInsensitiveContains(searchText) ||
                job.vehicleModel.localizedCaseInsensitiveContains(searchText) ||
                job.customerName.localizedCaseInsensitiveContains(searchText) ||
                job.vehicleNumber.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    func deleteJob(at offsets: IndexSet) {
        for index in offsets {
            let jobToDelete = filteredJobs[index]
            dataStore.deleteRepairJob(jobToDelete)
        }
    }
    
    var body: some View {
            VStack(spacing: 0) {
                RepairJobSearchBarView(searchText: $searchText)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 5)
                
                if filteredJobs.isEmpty {
                    RepairJobNoDataView()
                } else {
                    List {
                        ForEach(filteredJobs) { job in
                            NavigationLink(destination: RepairJobDetailView(job: job)) {
                                RepairJobListRowView(job: job)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                        }
                        .onDelete(perform: deleteJob)
                    }
                    .listStyle(PlainListStyle())
                    .background(RepairJobBackgroundColor)
                }
            }
            .navigationTitle("Repair Jobs")
            .navigationBarItems(trailing:
                Button(action: {
                    showingAddView = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(RepairJobAccentColor)
                }
            )
            .sheet(isPresented: $showingAddView) {
                RepairJobAddView()
                    .environmentObject(dataStore)
            }
        
    }
}




@available(iOS 14.0, *)
struct RepairJobSearchBarView: View {
    @Binding var searchText: String
    @State private var isEditing = false

    var body: some View {
        HStack {
            TextField("Search by Title, Vehicle, or Customer...", text: $searchText)
                .padding(7)
                .padding(.horizontal, 25)
                .background(Color(.systemGray6))
                .cornerRadius(8)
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
                                Image(systemName: "multiply.circle.fill")
                                    .foregroundColor(.gray)
                                    .padding(.trailing, 8)
                            }
                            .transition(.opacity)
                        }
                    }
                )
                .onTapGesture {
                    self.isEditing = true
                }
            
            if isEditing {
                Button(action: {
                    self.isEditing = false
                    self.searchText = ""
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }) {
                    Text("Cancel")
                }
                .padding(.trailing, 10)
                .transition(AnyTransition.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.spring())
    }
}

@available(iOS 14.0, *)
struct RepairJobNoDataView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "archivebox.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(Color.gray.opacity(0.6))
            
            Text("No Repair Jobs Found")
                .font(.title2)
                .foregroundColor(.gray)
            
            Text("Try adjusting your search or add a new job to get started.")
                .font(.subheadline)
                .foregroundColor(Color.gray.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding(50)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RepairJobBackgroundColor)
    }
}

@available(iOS 14.0, *)
struct RepairJobListRowView: View {
    let job: RepairJob

    var statusColor: Color {
        switch job.status {
        case "Completed": return .green
        case "In Progress": return .orange
        case "Pending": return .yellow
        default: return .gray
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.jobTitle)
                        .font(.headline)
                        .lineLimit(1)
                    
                    HStack(spacing: 5) {
                        Image(systemName: job.isUrgent ? "bolt.fill" : "calendar.badge.clock")
                            .foregroundColor(job.isUrgent ? .red : RepairJobAccentColor)
                        
                        Text(job.priorityLevel)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                        
                        Text(job.lockType)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                
                Text(job.status)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(statusColor)
                    .cornerRadius(8)
            }
            
            Divider()
            
            VStack(spacing: 8) {
                HStack {
                    RepairJobListRowItem(icon: "person.circle.fill", label: "Customer", value: job.customerName)
                    Spacer()
                    RepairJobListRowItem(icon: "gearshape.2.fill", label: "Assigned", value: job.assignedTo)
                }
                
                HStack {
                    RepairJobListRowItem(icon: "car.fill", label: "Vehicle", value: "\(job.vehicleModel) (\(job.vehicleType))")
                    Spacer()
                    RepairJobListRowItem(icon: "number.square", label: "Reg No.", value: job.vehicleNumber)
                }
                
                HStack {
                    RepairJobListRowItem(icon: "clock.fill", label: "Hours (A/E)", value: "\(String(format: "%.1f", job.actualHours))/\(String(format: "%.1f", job.estimatedHours))h")
                    Spacer()
                    RepairJobListRowItem(icon: "calendar", label: "Created", value: job.createdDate.shortDateString)
                }
                
                HStack {
                    RepairJobListRowItem(icon: "shield.checkered", label: "Warranty", value: job.warrantyPeriod)
                    Spacer()
                    RepairJobListRowItem(icon: "star.fill", label: "Rating", value: job.rating > 0 ? job.rating.ratingString : "N/A")
                }
                
                HStack{
                    VStack{
                        RepairJobListRowItem(icon: "dollarsign.circle", label: "Cost Est.", value: job.costEstimate.currencyString)
                        RepairJobListRowItem(icon: "banknote.fill", label: "Total Cost", value: job.totalCost.currencyString)
                        RepairJobListRowItem(icon: "calendar.badge.checkmark", label: "Completed", value: job.completionDate?.shortDateString ?? "N/A")
                        RepairJobListRowItem(icon: "creditcard.fill", label: "Payment", value: job.paymentStatus)
                        
                    }
                    Spacer()
                    
                    
                }



            }
            .font(.caption)
            .foregroundColor(.secondary)
            
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
        .padding(.vertical, 5)
    }
}

@available(iOS 14.0, *)
struct RepairJobListRowItem: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundColor(RepairJobAccentColor.opacity(0.7))
            Text(label)
                .fontWeight(.bold)
                .textCase(.uppercase)
                .font(.system(size: 8))
            
            Text(value)
                .lineLimit(1)
        }
    }
}
