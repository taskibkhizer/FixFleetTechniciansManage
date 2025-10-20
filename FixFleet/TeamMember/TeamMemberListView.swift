

import SwiftUI


@available(iOS 14.0, *)
struct TeamMemberListView: View {
    @EnvironmentObject var dataStore: OfflineDataStore
    @State private var searchText: String = ""
    @State private var showingAddView: Bool = false
    
    var filteredMembers: [TeamMember] {
        if searchText.isEmpty {
            return dataStore.teamMembers
        } else {
            return dataStore.teamMembers.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.role.localizedCaseInsensitiveContains(searchText) ||
                $0.assignedArea.localizedCaseInsensitiveContains(searchText) ||
                $0.specialization.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
            VStack(spacing: 0) {
                TeamMemberSearchBarView(searchText: $searchText)
                
                if filteredMembers.isEmpty {
                    TeamMemberNoDataView()
                    Spacer()
                } else {
                    List {
                        ForEach(filteredMembers) { member in
                            NavigationLink(destination: TeamMemberDetailView(member: member)) {
                                TeamMemberListRowView(member: member)
                                    .listRowInsets(EdgeInsets())
                                    .background(Color(.systemGroupedBackground))
                            }
                        }
                        .onDelete { indexSet in
                            deleteMembers(at: indexSet)
                        }
                        .listRowBackground(Color(.systemGroupedBackground))
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
            .navigationTitle("Team Members")
            .navigationBarItems(trailing:
                Button(action: {
                    showingAddView = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color.blue)
                }
            )
            .sheet(isPresented: $showingAddView) {
                TeamMemberAddView()
                    .environmentObject(dataStore)
            }
        
    }
    
    private func deleteMembers(at offsets: IndexSet) {
        let membersToDelete = offsets.map { self.filteredMembers[$0] }
        for member in membersToDelete {
            dataStore.deleteTeamMember(member)
        }
    }
}



@available(iOS 14.0, *)
struct TeamMemberSearchBarView: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color(.secondaryLabel))
            
            TextField("Search by name, role, or area...", text: $searchText)
                .font(.callout)
                .padding(.vertical, 8)
                .padding(.leading, 5)
                .foregroundColor(Color(.label))
                .overlay(
                    HStack {
                        Spacer()
                        if !searchText.isEmpty {
                            Button(action: {
                                withAnimation {
                                    searchText = ""
                                }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Color(.secondaryLabel))
                            }
                            .padding(.trailing, 8)
                        }
                    }
                )
        }
        .padding(.horizontal, 10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal, 15)
        .padding(.top, 8)
    }
}

@available(iOS 14.0, *)
struct TeamMemberListRowView: View {
    let member: TeamMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(member.name)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Color(.label))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "briefcase.fill")
                            .foregroundColor(Color.blue)
                            .font(.caption)
                        Text(member.role)
                            .font(.subheadline)
                            .foregroundColor(Color(.secondaryLabel))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .foregroundColor(Color.yellow)
                        Text(String(format: "%.1f", member.rating))
                            .font(.headline)
                            .fontWeight(.medium)
                    }
                    .padding(5)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    
                    Text(member.availabilityStatus)
                        .font(.caption)
                        .foregroundColor(member.availabilityStatus == "Available" ? Color.green : Color.orange)
                        .fontWeight(.semibold)
                }
            }
            
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.systemGray5))
            
            VStack(spacing: 8) {
                HStack {
                    TeamMemberStatBubble(icon: "calendar", title: "Join Date", value: member.joinDate, format: "MMM dd, yyyy")
                    Spacer()
                    TeamMemberStatBubble(icon: "bolt.fill", title: "Exp. (Yrs)", value: String(member.experienceYears))
                }
                
                HStack {
                    TeamMemberStatBubble(icon: "list.number", title: "Jobs Done", value: String(member.totalJobsDone))
                    Spacer()
                    TeamMemberStatBubble(icon: "dollarsign.square.fill", title: "Rate (HR)", value: String(format: "%.0f", member.hourlyRate))
                }
                
                HStack {
                    TeamMemberStatBubble(icon: "map.fill", title: "Area", value: member.assignedArea.isEmpty ? "N/A" : member.assignedArea)
                    Spacer()
                    TeamMemberStatBubble(icon: member.onLeave ? "bed.double.fill" : "figure.walk", title: "Leave", value: member.onLeave ? "On Leave" : "Working")
                }
            }
            .padding(.vertical, 5)
            
            VStack(alignment: .leading, spacing: 5) {
                TeamMemberTinyDetailRow(icon: "target", label: "Specialization", value: member.specialization)
                TeamMemberTinyDetailRow(icon: "clock", label: "Shift", value: member.shiftTiming)
                TeamMemberTinyDetailRow(icon: "graduationcap", label: "Certifications", value: member.certifications.first ?? "None")
                TeamMemberTinyDetailRow(icon: "wrench.and.screwdriver", label: "Tool Kit", value: member.toolKitID)
                TeamMemberTinyDetailRow(icon: "phone.circle", label: "Contact", value: member.phoneNumber)
                TeamMemberTinyDetailRow(icon: "safari", label: "Work Type", value: member.preferredWorkType)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 15)
        .padding(.vertical, 8)
    }
}

@available(iOS 14.0, *)
struct TeamMemberStatBubble: View {
    let icon: String
    let title: String
    let value: String
    var format: String? = nil
    let date: Date?
    
    init(icon: String, title: String, value: String) {
        self.icon = icon
        self.title = title
        self.value = value
        self.date = nil
    }
    
    init(icon: String, title: String, value: Date, format: String) {
        self.icon = icon
        self.title = title
        self.value = ""
        self.format = format
        self.date = value
    }
    
    var displayValue: String {
        if let date = date, let format = format {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            return formatter.string(from: date)
        }
        return value
    }
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(Color.blue)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(Color(.secondaryLabel))
                Text(displayValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(.label))
            }
        }
    }
}

@available(iOS 14.0, *)
struct TeamMemberTinyDetailRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(Color(.systemGray))
            Text("\(label):")
                .font(.caption)
                .fontWeight(.medium)
            Text(value)
                .font(.caption)
                .foregroundColor(Color(.label))
        }
    }
}

@available(iOS 14.0, *)
struct TeamMemberNoDataView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "person.3.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(Color(.systemGray))
                .opacity(0.6)
            
            Text("No Team Members Found")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Color(.secondaryLabel))
            
            Text("Try refining your search or add a new team member using the '+' button.")
                .font(.subheadline)
                .foregroundColor(Color(.systemGray))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 50)
    }
}
