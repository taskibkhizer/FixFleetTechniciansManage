
import SwiftUI

@available(iOS 14.0, *)
struct TeamMemberDetailView: View {
    let member: TeamMember
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
    
    var body: some View {
        ZStack {
            Color(.systemGray6).edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 15) {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(Color.blue)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(member.name)
                                    .font(.title2)
                                    .fontWeight(.heavy)
                                    .foregroundColor(Color.white)
                                
                                Text(member.role)
                                    .font(.headline)
                                    .foregroundColor(Color.white.opacity(0.8))
                            }
                            Spacer()
                            
                            VStack {
                                Text(String(format: "%.1f", member.rating))
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.yellow)
                                Image(systemName: "star.fill")
                                    .foregroundColor(Color.yellow)
                            }
                        }
                        .padding(.horizontal)
                        
                        Text(member.specialization)
                            .font(.subheadline)
                            .foregroundColor(Color.white)
                            .padding(.horizontal)
                        
                        HStack {
                            Image(systemName: member.onLeave ? "briefcase.fill" : "figure.walk.circle.fill")
                            Text(member.onLeave ? "On Leave" : member.availabilityStatus)
                        }
                        .font(.caption)
                        .foregroundColor(Color.white)
                        .padding(.vertical, 5)
                        .padding(.horizontal, 10)
                        .background(member.onLeave ? Color.red.opacity(0.7) : Color.green.opacity(0.7))
                        .cornerRadius(5)
                        .padding(.horizontal)
                        
                    }
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
                    .background(LinearGradient(gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    .shadow(radius: 5, y: 5)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Core Information")
                            .font(.headline)
                            .padding(.bottom, 5)
                            .foregroundColor(Color(.systemGray))
                        
                        TeamMemberDetailFieldRow(label: "Job Title", value: member.role, iconName: "briefcase", isImportant: true)
                        TeamMemberDetailFieldRow(label: "Specialization", value: member.specialization, iconName: "target", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Hourly Rate", value: "PKR \(String(format: "%.2f", member.hourlyRate))", iconName: "dollarsign.circle", isImportant: true)
                        TeamMemberDetailFieldRow(label: "Experience", value: "\(member.experienceYears) Years", iconName: "chart.bar", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Total Jobs", value: "\(member.totalJobsDone)", iconName: "list.number", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Rating (5.0)", value: String(format: "%.1f", member.rating), iconName: "star.lefthalf.fill", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Join Date", value: dateFormatter.string(from: member.joinDate), iconName: "calendar", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Availability", value: member.availabilityStatus, iconName: "waveform.circle.fill", isImportant: member.availabilityStatus == "Available")
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Contact & Location")
                            .font(.headline)
                            .padding(.bottom, 5)
                            .foregroundColor(Color(.systemGray))
                        
                        TeamMemberDetailFieldRow(label: "Phone", value: member.phoneNumber, iconName: "phone.fill", isImportant: true)
                        TeamMemberDetailFieldRow(label: "Emergency", value: member.emergencyContact, iconName: "exclamationmark.triangle.fill", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Email", value: member.email.isEmpty ? "N/A" : member.email, iconName: "envelope.fill", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Address", value: member.address, iconName: "house.fill", isImportant: false)
                        TeamMemberDetailFieldRow(label: "City / Country", value: "\(member.city), \(member.country)", iconName: "map.fill", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Assigned Area", value: member.assignedArea, iconName: "location.fill", isImportant: true)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Administrative Details")
                            .font(.headline)
                            .padding(.bottom, 5)
                            .foregroundColor(Color(.systemGray))
                        
                        TeamMemberDetailFieldRow(label: "Shift Timing", value: member.shiftTiming, iconName: "clock", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Work Type", value: member.preferredWorkType, iconName: "hammer", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Tool Kit ID", value: member.toolKitID, iconName: "wrench", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Safety Clearance", value: member.safetyClearance ? "Yes" : "No", iconName: member.safetyClearance ? "lock.fill" : "lock.open.fill", isImportant: member.safetyClearance)
                        TeamMemberDetailFieldRow(label: "On Leave", value: member.onLeave ? "Yes" : "No", iconName: "bed.double.fill", isImportant: member.onLeave)
                        TeamMemberDetailFieldRow(label: "Trainings Done", value: "\(member.completedTrainings)", iconName: "person.crop.rectangle.stack", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Last Update", value: dateFormatter.string(from: member.lastUpdated), iconName: "arrow.counterclockwise", isImportant: false)
                        TeamMemberDetailFieldRow(label: "Languages", value: member.languagesSpoken.joined(separator: ", "), iconName: "globe", isImportant: false)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes & Remarks")
                            .font(.headline)
                            .foregroundColor(Color(.systemGray))
                        
                        Group {
                            Text("**Certifications:** \(member.certifications.joined(separator: ", "))")
                            Text("**Notes:** \(member.notes)")
                            Text("**Remarks:** \(member.remarks)")
                        }
                        .font(.callout)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray5))
                        .cornerRadius(8)
                    }
                    .padding()
                }
                .padding(.bottom, 20)
            }
        }
        .navigationTitle(member.name)
    }
}

@available(iOS 14.0, *)
struct TeamMemberDetailFieldRow: View {
    let label: String
    let value: String
    let iconName: String
    let isImportant: Bool
    
    var body: some View {
        HStack(alignment: .top) {
            HStack(spacing: 5) {
                Image(systemName: iconName)
                    .foregroundColor(Color.blue)
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(Color(.secondaryLabel))
            }
            .frame(width: 120, alignment: .leading)
            
            Spacer()
            
            Text(value)
                .font(isImportant ? .headline : .subheadline)
                .fontWeight(isImportant ? .bold : .regular)
                .foregroundColor(isImportant ? Color.green : Color(.label))
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 8)
    }
}

