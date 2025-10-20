
import SwiftUI

@available(iOS 14.0, *)
struct AppointmentListView: View {
    @EnvironmentObject var dataStore: OfflineDataStore
    @State private var isShowingAddView = false
    @State private var searchText = ""

    var filteredAppointments: [Appointment] {
        if searchText.isEmpty {
            return dataStore.appointments
        } else {
            return dataStore.appointments.filter { appointment in
                appointment.title.localizedCaseInsensitiveContains(searchText) ||
                appointment.customerName.localizedCaseInsensitiveContains(searchText) ||
                appointment.technicianName.localizedCaseInsensitiveContains(searchText) ||
                appointment.serviceType.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    private func deleteAppointment(at offsets: IndexSet) {
        for index in offsets {
            // Get the correct appointment from filteredAppointments
            let appointmentToDelete = filteredAppointments[index]
            dataStore.deleteAppointment(appointmentToDelete)
        }
    }

    var body: some View {
        VStack {
            AppointmentSearchBarView(searchText: $searchText)
                .padding(.horizontal)

            if filteredAppointments.isEmpty {
                AppointmentNoDataView(message: searchText.isEmpty ? "No appointments scheduled." : "No matching appointments found.")
            } else {
                List {
                    ForEach(filteredAppointments) { appointment in
                        NavigationLink(destination: AppointmentDetailView(appointment: appointment)) {
                            AppointmentListRowView(appointment: appointment)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: deleteAppointment) // ✅ Enable swipe-to-delete
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle("Appointments 🗓️")
        .navigationBarItems(
            trailing: HStack {
                EditButton() // Optional: Enables Edit mode for deletion
                Button(action: { isShowingAddView = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        )
        .sheet(isPresented: $isShowingAddView) {
            AppointmentAddView()
                .environmentObject(dataStore)
        }
    }
}

@available(iOS 14.0, *)
struct AppointmentSearchBarView: View {
    @Binding var searchText: String
    @State private var isEditing = false

    var body: some View {
        HStack {
            TextField("Search appointments...", text: $searchText)
                .padding(8)
                .padding(.leading, 35)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .overlay(
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                            .padding(.leading, 10)
                        Spacer()

                        if isEditing && !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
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

            if isEditing {
                Button("Cancel") {
                    self.isEditing = false
                    self.searchText = ""
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .transition(.move(edge: .trailing))
                .animation(.default)
            }
        }
    }
}

@available(iOS 14.0, *)
struct AppointmentListRowView: View {
    let appointment: Appointment

    private var statusColor: Color {
        switch appointment.status {
        case "Completed": return .green
        case "Scheduled": return .blue
        case "Cancelled": return .red
        default: return .orange
        }
    }

    private var priorityColor: Color {
        switch appointment.priority {
        case "High": return .red
        case "Medium": return .orange
        default: return .gray
        }
    }
    
    private var paymentStatusColor: Color {
        switch appointment.paymentStatus {
        case "Paid": return .green
        case "Pending": return .orange
        default: return Color(red: 0.5, green: 0.1, blue: 0.8)
        }
    }

    var body: some View {
        VStack(spacing: 15) {

            HStack(spacing: 4) {
                Text(appointmentDateFormatter.string(from: appointment.appointmentDate))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()
                Text(appointment.appointmentTime)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }.padding(10)
            .frame(maxWidth: .infinity)
            .background(Color.blue.opacity(0.8))
            .cornerRadius(15)
            .shadow(color: .blue.opacity(0.4), radius: 5, x: 0, y: 5)

            VStack(alignment: .leading, spacing: 4) {

                HStack(alignment: .firstTextBaseline) {
                    Text(appointment.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Spacer()

                    Text(appointment.status)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(statusColor)
                        .cornerRadius(5)
                }

                HStack {
                    Image(systemName: "person.circle.fill").foregroundColor(.gray)
                    Text(appointment.customerName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("•")
                        .foregroundColor(.gray)

                    Image(systemName: "wrench.fill").foregroundColor(.gray)
                    Text(appointment.technicianName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Image(systemName: "gear").foregroundColor(.gray)
                    Text(appointment.serviceType)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    Text("•")
                        .foregroundColor(.gray)

                    Image(systemName: "mappin").foregroundColor(.gray)
                    Text(appointment.locationAddress)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                HStack {
                    Image(systemName: "dollarsign.circle.fill").foregroundColor(.green)
                    Text("Est: \(Int(appointment.costEstimate)) PKR")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)

                    Text("•")
                        .foregroundColor(.gray)

                    Text(appointment.paymentStatus)
                        .font(.caption)
                        .foregroundColor(paymentStatusColor)

                    if appointment.requiresParts {
                        Text("•")
                            .foregroundColor(.gray)
                        Image(systemName: "puzzlepiece.fill")
                            .foregroundColor(Color(red: 0.5, green: 0.1, blue: 0.8))
                        Text("Parts Req.")
                            .font(.caption)
                            .foregroundColor(Color(red: 0.5, green: 0.1, blue: 0.8))
                    }
                }

                HStack {
                    Image(systemName: "clock.fill").foregroundColor(.gray)
                    Text("Duration: \(appointment.durationMinutes) min")
                        .font(.caption)

                    Text("•")
                        .foregroundColor(.gray)

                    Text("Priority: \(appointment.priority)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(priorityColor)

                    if appointment.recurring {
                        Text("•")
                            .foregroundColor(.gray)
                        Image(systemName: "repeat").foregroundColor(.blue)
                        Text("Recur: \(appointment.recurringIntervalDays)d")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(15)
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 10)
    }
}

@available(iOS 14.0, *)
struct AppointmentNoDataView: View {
    let message: String

    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.largeTitle)
                .foregroundColor(.gray)

            Text("Oops!")
                .font(.title2)
                .fontWeight(.bold)

            Text(message)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button(action: { }) {
                Text("Add New Appointment")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
