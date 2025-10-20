
import SwiftUI

@available(iOS 14.0, *)
struct RepairJobDetailView: View {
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
        ZStack {
            RepairJobBackgroundColor.edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text(job.jobTitle)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(RepairJobAccentColor)
                        
                        Text(job.jobDescription)
                            .font(.body)
                            .foregroundColor(.gray)
                        
                        HStack {
                            Text(job.status)
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(statusColor)
                                .cornerRadius(10)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(job.rating > 0 ? "\(job.rating)" : "N/A")
                                    .fontWeight(.bold)
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Customer & Team")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(RepairJobAccentColor)
                        
                        VStack {
                            VStack(alignment: .leading, spacing: 10) {
                                RepairJobDetailFieldRow(label: "Customer Name", value: job.customerName, iconName: "person.fill", color: .customPurple)
                                RepairJobDetailFieldRow(label: "Contact", value: job.customerContact, iconName: "phone.fill", color: .customPurple)
                                RepairJobDetailFieldRow(label: "Location", value: job.locationAddress, iconName: "map.pin.fill", color: .customPurple)
                                RepairJobDetailFieldRow(label: "Assigned To", value: job.assignedTo, iconName: "gearshape.fill", color: .customPurple)
                            }
                            .frame(maxWidth: .infinity)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                RepairJobDetailFieldRow(label: "Priority Level", value: job.priorityLevel, iconName: "exclamationmark.circle.fill", color: .orange)
                                RepairJobDetailFieldRow(label: "Urgent", value: job.isUrgent ? "Yes" : "No", iconName: "bolt.fill", color: .orange)
                                RepairJobDetailFieldRow(label: "Follow-up", value: job.followUpRequired ? "Yes" : "No", iconName: "bell.fill", color: .orange)
                                RepairJobDetailFieldRow(label: "Reminder Date", value: job.reminderDate?.shortDateString ?? "N/A", iconName: "calendar.badge.plus", color: .orange)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Vehicle & Issue Info")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(RepairJobAccentColor)

                        RepairJobDetailFieldRow(label: "Vehicle Model", value: job.vehicleModel, iconName: "car.side.fill", color: .green)
                        RepairJobDetailFieldRow(label: "Vehicle Type", value: job.vehicleType, iconName: "truck.box.fill", color: .green)
                        RepairJobDetailFieldRow(label: "Registration No.", value: job.vehicleNumber, iconName: "number.square.fill", color: .green)
                        RepairJobDetailFieldRow(label: "Lock Type", value: job.lockType, iconName: "lock.open.fill", color: .green)
                        RepairJobDetailFieldRow(label: "Issue Type", value: job.issueType, iconName: "bandage.fill", color: .green)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Financial & Time Summary")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(RepairJobAccentColor)

                        VStack{
                            VStack(alignment: .leading, spacing: 10) {
                                RepairJobDetailFieldRow(label: "Cost Estimate", value: job.costEstimate.currencyString, iconName: "dollarsign.circle", color: .red)
                                RepairJobDetailFieldRow(label: "Total Cost", value: job.totalCost.currencyString, iconName: "tag.circle", color: .red)
                                RepairJobDetailFieldRow(label: "Payment Status", value: job.paymentStatus, iconName: "creditcard.fill", color: .red)
                                RepairJobDetailFieldRow(label: "Payment Method", value: job.paymentMethod, iconName: "arrow.right.square.fill", color: .red)
                                RepairJobDetailFieldRow(label: "Warranty Period", value: job.warrantyPeriod, iconName: "shield.lefthalf.fill", color: .red)
                            }
                            .frame(maxWidth: .infinity)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                RepairJobDetailFieldRow(label: "Est. Hours", value: String(format: "%.1f", job.estimatedHours) + "h", iconName: "timer", color: .customCyan)
                                RepairJobDetailFieldRow(label: "Actual Hours", value: String(format: "%.1f", job.actualHours) + "h", iconName: "clock.fill", color: .customCyan)
                                RepairJobDetailFieldRow(label: "Created Date", value: job.createdDate.shortDateString, iconName: "calendar", color: .customCyan)
                                RepairJobDetailFieldRow(label: "Updated Date", value: job.updatedDate.shortDateString, iconName: "calendar.badge.clock", color: .customCyan)
                                RepairJobDetailFieldRow(label: "Completion Date", value: job.completionDate?.shortDateString ?? "N/A", iconName: "calendar.badge.checkmark", color: .customCyan)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes & Remarks")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(RepairJobAccentColor)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Job Notes:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(job.notes.isEmpty ? "None" : job.notes)
                                .font(.body)
                        }
                        .padding(.top, 5)

                        Divider()
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Technician Remarks:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(job.remarks.isEmpty ? "None" : job.remarks)
                                .font(.body)
                        }
                        .padding(.bottom, 5)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .cornerRadius(20)
                    .padding(.horizontal)
                    .padding(.bottom, 30)

                }
            }
        }
        .navigationTitle("Job Details")
    }
}


@available(iOS 14.0, *)
struct RepairJobDetailFieldRow: View {
    let label: String
    let value: String
    let iconName: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(color)
                .frame(width: 20)
            
            Text(label)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 5)
    }
}

