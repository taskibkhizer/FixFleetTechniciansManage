
import SwiftUI

@available(iOS 14.0, *)
struct CustomerDetailView: View {
    let customer: Customer
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        return dateFormatter.string(from: date)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerView
                
                CustomerDetailSection(header: "Vehicle Details", icon: "car.circle.fill") {
                    VStack(spacing: 8) {
                        CustomerDetailFieldRow(label: "Make", value: customer.vehicleMake)
                        CustomerDetailFieldRow(label: "Model", value: customer.vehicleModel)
                        CustomerDetailFieldRow(label: "Year", value: String(customer.vehicleYear))
                        CustomerDetailFieldRow(label: "Number", value: customer.vehicleNumber)
                        CustomerDetailFieldRow(label: "Preferred Lock", value: customer.preferredLockType)
                    }
                }
                
                CustomerDetailSection(header: "Service & Financials", icon: "scroll.fill") {
                    VStack(spacing: 8) {
                        CustomerDetailFieldRow(label: "Account Status", value: customer.accountStatus)
                        CustomerDetailFieldRow(label: "Total Visits", value: "\(customer.totalVisits)")
                        CustomerDetailFieldRow(label: "Total Spent", value: String(format: "PKR %.2f", customer.totalSpent))
                        CustomerDetailFieldRow(label: "Loyalty Points", value: "\(customer.loyaltyPoints) pts")
                        CustomerDetailFieldRow(label: "Last Service", value: formatDate(customer.lastServiceDate))
                        CustomerDetailFieldRow(label: "Created Date", value: formatDate(customer.createdDate))
                        CustomerDetailFieldRow(label: "Updated Date", value: formatDate(customer.updatedDate))
                    }
                }
                
                CustomerDetailSection(header: "Contact & Team", icon: "phone.fill.badge.checkmark") {
                    VStack(spacing: 8) {
                        CustomerDetailFieldRow(label: "Phone", value: customer.phoneNumber)
                        CustomerDetailFieldRow(label: "Email", value: customer.email)
                        CustomerDetailFieldRow(label: "Emergency Contact", value: customer.emergencyContact.isEmpty ? "N/A" : customer.emergencyContact)
                        CustomerDetailFieldRow(label: "Preferred Tech", value: customer.preferredTechnician.isEmpty ? "Any" : customer.preferredTechnician)
                        CustomerDetailFieldRow(label: "Referred By", value: customer.referredBy.isEmpty ? "N/A" : customer.referredBy)
                    }
                }
                
                CustomerDetailSection(header: "Location", icon: "mappin.and.ellipse") {
                    VStack(spacing: 8) {
                        CustomerDetailFieldRow(label: "Address", value: customer.address)
                        CustomerDetailFieldRow(label: "City", value: customer.city)
                        CustomerDetailFieldRow(label: "Postal Code", value: customer.postalCode)
                        CustomerDetailFieldRow(label: "Country", value: customer.country)
                    }
                }
                
                CustomerDetailSection(header: "Policies & Reminders", icon: "shield.lefthalf.fill") {
                    VStack(spacing: 8) {
                        CustomerDetailFieldRow(label: "Has Warranty", value: customer.hasWarranty ? "Yes" : "No")
                        CustomerDetailFieldRow(label: "Privacy Consent", value: customer.privacyConsent ? "Given" : "Not Given")
                        CustomerDetailFieldRow(label: "Reminders", value: customer.reminderPreference ? "Enabled" : "Disabled")
                        if customer.reminderPreference {
                            CustomerDetailFieldRow(label: "Next Reminder", value: formatDate(customer.reminderDate))
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 16) {
                    if !customer.contactNotes.isEmpty {
                        CustomerDetailNotesSection(title: "Contact Notes", text: customer.contactNotes, icon: "note.text")
                    }
                    if !customer.feedback.isEmpty {
                        CustomerDetailNotesSection(title: "Feedback", text: customer.feedback, icon: "text.bubble.fill")
                    }
                }
            }
            .padding()
        }
        .background(Color(UIColor.systemGray6))
        .navigationTitle(customer.name)
    }
    
    private var headerView: some View {
        HStack(spacing: 16) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(customer.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack(spacing: 20) {
                    Label(customer.phoneNumber, systemImage: "phone.fill")
                    Label(customer.email, systemImage: "envelope.fill")
                }
                .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(12)
    }
}

@available(iOS 14.0, *)
struct CustomerDetailSection<Content: View>: View {
    let header: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CustomerDetailSectionHeader(title: header, icon: icon)
            VStack(alignment: .leading, spacing: 10) {
                content
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.systemBackground))
            .cornerRadius(12)
        }
    }
}

@available(iOS 14.0, *)
struct CustomerDetailNotesSection: View {
    let title: String
    let text: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CustomerDetailSectionHeader(title: title, icon: icon)
            Text(text)
                .font(.body)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(UIColor.systemBackground))
                .cornerRadius(12)
        }
    }
}

@available(iOS 14.0, *)
struct CustomerDetailSectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        Label(title, systemImage: icon)
            .font(Font.title3.weight(.semibold))
            .foregroundColor(.secondary)
            .padding(.leading, 8)
    }
}

@available(iOS 14.0, *)
struct CustomerDetailFieldRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.headline)
                .foregroundColor(.primary)
                .frame(width: 150, alignment: .leading)
            
            Text(value)
                .font(.body)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
