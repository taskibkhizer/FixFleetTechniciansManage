
import SwiftUI

@available(iOS 14.0, *)
struct AppointmentDetailView: View {
    let appointment: Appointment

    private var priorityColor: Color {
        switch appointment.priority {
        case "High": return .red
        case "Medium": return .orange
        default: return .gray
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                VStack(alignment: .leading, spacing: 5) {
                    Text(appointment.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    HStack {
                        Image(systemName: "calendar.badge.clock.fill")
                        Text("\(appointmentDateFormatter.string(from: appointment.appointmentDate)) at \(appointment.appointmentTime) (\(appointment.durationMinutes) min)")
                    }
                    .font(.headline)
                    .foregroundColor(.accentColor)

                    HStack {
                        AppointmentStatusBadge(status: appointment.status)

                        Text("Priority: \(appointment.priority)")
                            .font(.callout)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(priorityColor)
                            .clipShape(Capsule())
                    }
                    .padding(.top, 5)

                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(15)

                VStack(alignment: .leading, spacing: 10) {
                    AppointmentDetailSectionHeaderView(title: "People & Location 📍")

                    HStack(alignment: .top, spacing: 20) {
                        VStack(alignment: .leading, spacing: 10) {
                            AppointmentDetailFieldRow(label: "Customer Name", value: appointment.customerName, icon: "person.fill")
                            AppointmentDetailFieldRow(label: "Contact", value: appointment.contactNumber, icon: "phone.fill")
                            AppointmentDetailFieldRow(label: "Location", value: appointment.locationAddress, icon: "mappin.and.ellipse")
                            AppointmentDetailFieldRow(label: "Vehicle Model", value: appointment.vehicleModel, icon: "car.fill")
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            AppointmentDetailFieldRow(label: "Technician", value: appointment.technicianName, icon: "wrench.and.screwdriver.fill")
                            AppointmentDetailFieldRow(label: "Service Type", value: appointment.serviceType, icon: "gearshape.fill")
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(15)

                VStack(alignment: .leading, spacing: 10) {
                    AppointmentDetailSectionHeaderView(title: "Financial & Codes 💸")

                    HStack {
                        AppointmentDetailFieldRow(label: "Cost Estimate", value: "\(Int(appointment.costEstimate)) PKR", icon: "dollarsign.circle.fill")
                            .frame(maxWidth: .infinity)
                        AppointmentDetailFieldRow(label: "Payment Status", value: appointment.paymentStatus, icon: "creditcard.fill")
                            .frame(maxWidth: .infinity)
                    }

                    HStack {
                        AppointmentDetailFieldRow(label: "Confirmation Code", value: appointment.confirmationCode, icon: "number.square.fill")
                            .frame(maxWidth: .infinity)
                        AppointmentDetailFieldRow(label: "Requires Parts", value: appointment.requiresParts ? "Yes" : "No", icon: "puzzlepiece.fill")
                            .frame(maxWidth: .infinity)
                    }

                    AppointmentDetailFieldRow(label: "Created Date", value: appointmentDateFormatter.string(from: appointment.createdDate), icon: "doc.text.fill")
                    AppointmentDetailFieldRow(label: "Updated Date", value: appointmentDateFormatter.string(from: appointment.updatedDate), icon: "arrow.clockwise.circle.fill")
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(15)

                VStack(alignment: .leading, spacing: 10) {
                    AppointmentDetailSectionHeaderView(title: "Scheduling & Follow-up 🔔")

                    HStack {
                        AppointmentDetailFieldRow(label: "Reminder Enabled", value: appointment.reminderEnabled ? "Yes" : "No", icon: "bell.fill")
                            .frame(maxWidth: .infinity)

                        if let reminderDate = appointment.reminderDate {
                            AppointmentDetailFieldRow(label: "Reminder Date", value: appointmentDateFormatter.string(from: reminderDate), icon: "calendar.badge.clock")
                                .frame(maxWidth: .infinity)
                        } else {
                            AppointmentDetailFieldRow(label: "Reminder Date", value: "N/A", icon: "calendar.badge.clock")
                                .frame(maxWidth: .infinity)
                        }
                    }

                    HStack {
                        AppointmentDetailFieldRow(label: "Recurring", value: appointment.recurring ? "Yes" : "No", icon: "repeat.circle.fill")
                            .frame(maxWidth: .infinity)

                        AppointmentDetailFieldRow(label: "Interval Days", value: "\(appointment.recurringIntervalDays)", icon: "figure.walk")
                            .frame(maxWidth: .infinity)
                    }

                    if let followUpDate = appointment.followUpDate {
                        AppointmentDetailFieldRow(label: "Follow-up Date", value: appointmentDateFormatter.string(from: followUpDate), icon: "message.and.waveform.fill")
                    } else {
                        AppointmentDetailFieldRow(label: "Follow-up Date", value: "N/A", icon: "message.and.waveform.fill")
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(15)

                VStack(alignment: .leading, spacing: 10) {
                    AppointmentDetailSectionHeaderView(title: "Instructions & Notes 📝")

                    AppointmentDetailNotesBlock(label: "General Notes", note: appointment.notes)
                    AppointmentDetailNotesBlock(label: "Additional Instructions", note: appointment.additionalInstructions)
                    AppointmentDetailNotesBlock(label: "Feedback", note: appointment.feedback)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(15)

            }
            .padding()
        }
        .navigationTitle("Appointment Details")
    }
}

@available(iOS 14.0, *)
struct AppointmentDetailSectionHeaderView: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.title2)
            .fontWeight(.semibold)
            .foregroundColor(.blue)
            .padding(.bottom, 5)
    }
}

@available(iOS 14.0, *)
struct AppointmentDetailFieldRow: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack{
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(.accentColor)
                    Text(label)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.regular)
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(5)
        .background(Color.white.opacity(0.8))
        .cornerRadius(5)
    }
}

@available(iOS 14.0, *)
struct AppointmentStatusBadge: View {
    let status: String

    private var color: Color {
        switch status {
        case "Completed": return .green
        case "Scheduled": return .blue
        case "Cancelled": return .red
        default: return .orange
        }
    }

    var body: some View {
        Text(status)
            .font(.callout)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(color)
            .clipShape(Capsule())
    }
}

@available(iOS 14.0, *)
struct AppointmentDetailNotesBlock: View {
    let label: String
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.blue)

            Text(note.isEmpty ? "No \(label.lowercased())." : note)
                .font(.body)
                .foregroundColor(.primary)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
}
