

import SwiftUI
import Foundation

let appointmentDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    return formatter
}()

let appointmentTimeFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .none
    formatter.timeStyle = .short
    return formatter
}()

@available(iOS 14.0, *)
struct AppointmentAddView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var dataStore: OfflineDataStore

    @State private var title: String = ""
    @State private var appointmentDate: Date = Date()
    @State private var appointmentTime: String = "10:00 AM"
    @State private var durationMinutes: Int = 60
    @State private var customerName: String = ""
    @State private var contactNumber: String = ""
    @State private var locationAddress: String = ""
    @State private var vehicleModel: String = ""
    @State private var serviceType: String = ""
    @State private var technicianName: String = ""
    @State private var priority: String = "Medium"
    @State private var status: String = "Scheduled"
    @State private var notes: String = ""
    @State private var reminderEnabled: Bool = true
    @State private var reminderDate: Date = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
    @State private var recurring: Bool = false
    @State private var recurringIntervalDays: Int = 0
    @State private var paymentStatus: String = "Pending"
    @State private var costEstimate: Double = 0.0
    @State private var confirmationCode: String = ""
    @State private var requiresParts: Bool = false
    @State private var additionalInstructions: String = ""
    @State private var followUpDate: Date = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date())!
    @State private var feedback: String = ""

    @State private var showAlert = false
    @State private var alertMessage = ""

    private let priorityOptions = ["High", "Medium", "Low"]
    private let statusOptions = ["Scheduled", "Confirmed", "Completed", "Cancelled"]
    private let paymentStatusOptions = ["Pending", "Paid", "Partially Paid"]

    private func validateForm() -> (isValid: Bool, errors: [String]) {
        var errors: [String] = []
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Title is required.")
        }
        if customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Customer Name is required.")
        }
        if contactNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Contact Number is required.")
        }
        if locationAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Location is required.")
        }
        if serviceType.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Service Type is required.")
        }
        if technicianName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Technician Name is required.")
        }
        if costEstimate <= 0 {
            errors.append("Cost Estimate must be greater than zero.")
        }

        return (errors.isEmpty, errors)
    }

    private func saveAppointment() {
        let (isValid, errors) = validateForm()

        if !isValid {
            alertMessage = "Please fix the following errors:\n" + errors.joined(separator: "\n")
            showAlert = true
            return
        }

        let newAppointment = Appointment(
            id: UUID(),
            title: title,
            appointmentDate: appointmentDate,
            appointmentTime: appointmentTime,
            durationMinutes: durationMinutes,
            customerName: customerName,
            contactNumber: contactNumber,
            locationAddress: locationAddress,
            vehicleModel: vehicleModel,
            serviceType: serviceType,
            technicianName: technicianName,
            priority: priority,
            status: status,
            createdDate: Date(),
            updatedDate: Date(),
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderDate: reminderEnabled ? reminderDate : nil,
            recurring: recurring,
            recurringIntervalDays: recurring ? recurringIntervalDays : 0,
            paymentStatus: paymentStatus,
            costEstimate: costEstimate,
            confirmationCode: confirmationCode,
            requiresParts: requiresParts,
            additionalInstructions: additionalInstructions,
            followUpDate: followUpDate,
            feedback: feedback
        )

        dataStore.addAppointment(newAppointment)

        alertMessage = "✅ Appointment successfully added!"
        showAlert = true
    }

    var body: some View {
        NavigationView {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {

                    AppointmentAddSectionHeaderView(title: "General Details 📅")

                    VStack(spacing: 15) {
                        AppointmentAddFieldView(value: $title, placeholder: "Title*", iconName: "tag.fill")
                        AppointmentAddDatePickerView(selection: $appointmentDate, label: "Date*", iconName: "calendar")
                        AppointmentAddFieldView(value: $appointmentTime, placeholder: "Time (e.g., 10:00 AM)*", iconName: "clock.fill")
                        AppointmentAddNumericFieldView(value: $durationMinutes, placeholder: "Duration (min)", iconName: "timer.fill")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)

                    AppointmentAddSectionHeaderView(title: "Customer & Service Info 🧑‍🔧")

                    VStack(spacing: 15) {
                        AppointmentAddFieldView(value: $customerName, placeholder: "Customer Name*", iconName: "person.fill")
                        AppointmentAddFieldView(value: $contactNumber, placeholder: "Contact Number*", iconName: "phone.fill")
                        AppointmentAddFieldView(value: $locationAddress, placeholder: "Location Address*", iconName: "mappin.and.ellipse")
                        AppointmentAddFieldView(value: $vehicleModel, placeholder: "Vehicle Model", iconName: "car.fill")
                        AppointmentAddFieldView(value: $serviceType, placeholder: "Service Type*", iconName: "gearshape.2.fill")
                        AppointmentAddFieldView(value: $technicianName, placeholder: "Technician Name*", iconName: "wrench.and.screwdriver.fill")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)

                    AppointmentAddSectionHeaderView(title: "Status & Finance 💰")

                    VStack(spacing: 15) {
                        AppointmentAddPickerView(selection: $priority, label: "Priority", options: priorityOptions, iconName: "exclamationmark.triangle.fill")
                        AppointmentAddPickerView(selection: $status, label: "Status", options: statusOptions, iconName: "checkmark.circle.fill")

                        AppointmentAddNumericFieldView(value: $costEstimate, placeholder: "Cost Estimate*", iconName: "dollarsign.circle.fill")

                        AppointmentAddPickerView(selection: $paymentStatus, label: "Payment Status", options: paymentStatusOptions, iconName: "creditcard.fill")

                        AppointmentAddFieldView(value: $confirmationCode, placeholder: "Confirmation Code", iconName: "number.square.fill")

                        AppointmentAddToggleView(isOn: $requiresParts, label: "Requires Parts", iconName: "puzzlepiece.fill")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)

                    AppointmentAddSectionHeaderView(title: "Notes & Instructions 📝")

                    VStack(spacing: 15) {
                        AppointmentAddTextAreaView(text: $notes, placeholder: "General Notes")
                        AppointmentAddTextAreaView(text: $additionalInstructions, placeholder: "Additional Instructions")
                        AppointmentAddTextAreaView(text: $feedback, placeholder: "Feedback (Optional)")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)

                    AppointmentAddSectionHeaderView(title: "Follow-up & Reminders ⏰")

                    VStack(spacing: 15) {
                        AppointmentAddToggleView(isOn: $reminderEnabled, label: "Enable Reminder", iconName: "bell.fill")
                        if reminderEnabled {
                            AppointmentAddDatePickerView(selection: $reminderDate, label: "Reminder Date", iconName: "bell")
                        }

                        AppointmentAddDatePickerView(selection: $followUpDate, label: "Follow-up Date", iconName: "message.and.waveform.fill")

                        AppointmentAddToggleView(isOn: $recurring, label: "Recurring Appointment", iconName: "repeat")
                        if recurring {
                            AppointmentAddNumericFieldView(value: $recurringIntervalDays, placeholder: "Recurring Interval (Days)", iconName: "calendar.badge.plus")
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)

                    Button(action: saveAppointment) {
                        Text("Save New Appointment")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.top, 10)

                }
                .padding()
            }
            .navigationTitle("New Appointment")
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text(alertMessage.contains("✅") ? "Success" : "Validation Error"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK")) {
                        if alertMessage.contains("✅") {
                            self.presentationMode.wrappedValue.dismiss()
                        }
                    }
                )
            }
        }
    }
}

@available(iOS 14.0, *)
struct AppointmentAddSectionHeaderView: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.title3)
            .fontWeight(.bold)
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 10)
            .padding(.bottom, 5)
    }
}

@available(iOS 14.0, *)
struct AppointmentAddFieldView: View {
    @Binding var value: String
    let placeholder: String
    let iconName: String

    var body: some View {
        ZStack(alignment: .leading) {
            Text(placeholder)
                .font(.caption)
                .foregroundColor(.gray)
                .offset(y: value.isEmpty ? 0 : -20)
                .scaleEffect(value.isEmpty ? 1 : 0.8, anchor: .leading)
                .padding(.horizontal, 40)

            HStack {
                Image(systemName: iconName)
                    .foregroundColor(.accentColor)
                    .frame(width: 25)
                TextField("", text: $value)
                    .padding(.vertical, 8)
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 5)
            .padding(.top, 10)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
            )
        }
        .animation(.easeInOut(duration: 0.2), value: value)
    }
}

@available(iOS 14.0, *)
struct AppointmentAddNumericFieldView: View {
    @Binding var value: Double
    @State private var textValue: String
    let placeholder: String
    let iconName: String

    init(value: Binding<Double>, placeholder: String, iconName: String) {
        self._value = value
        self.placeholder = placeholder
        self.iconName = iconName
        self._textValue = State(initialValue: String(format: "%.0f", value.wrappedValue))
    }

    init(value: Binding<Int>, placeholder: String, iconName: String) {
        self._value = Binding(
            get: { Double(value.wrappedValue) },
            set: { value.wrappedValue = Int($0) }
        )
        self.placeholder = placeholder
        self.iconName = iconName
        self._textValue = State(initialValue: "\(value.wrappedValue)")
    }

    var body: some View {
        ZStack(alignment: .leading) {
            Text(placeholder)
                .font(.caption)
                .foregroundColor(.gray)
                .offset(y: -20)
                .scaleEffect(0.8, anchor: .leading)
                .padding(.horizontal, 40)

            HStack {
                Image(systemName: iconName)
                    .foregroundColor(.accentColor)
                    .frame(width: 25)
                TextField("", text: $textValue)
                    .keyboardType(.decimalPad)
                    .padding(.vertical, 8)
                    .foregroundColor(.primary)
                    .onChange(of: textValue) { newValue in
                        if let number = Double(newValue) {
                            value = number
                        } else if newValue.isEmpty {
                            value = 0
                        }
                    }
            }
            .padding(.horizontal, 5)
            .padding(.top, 10)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
            )
        }
        .animation(.easeInOut(duration: 0.2), value: textValue)
    }
}

@available(iOS 14.0, *)
struct AppointmentAddTextAreaView: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(Color.gray.opacity(0.7))
                    .padding(.top, 8)
                    .padding(.leading, 5)
            }
            TextEditor(text: $text)
                .frame(minHeight: 80, maxHeight: 150)
                .padding(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                )
        }
        .font(.body)
    }
}

@available(iOS 14.0, *)
struct AppointmentAddDatePickerView: View {
    @Binding var selection: Date
    let label: String
    let iconName: String

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.accentColor)
                .frame(width: 25)

            Text(label)
                .foregroundColor(.primary)

            Spacer()

            DatePicker("", selection: $selection, displayedComponents: .date)
                .labelsHidden()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 5)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
        )
    }
}

@available(iOS 14.0, *)
struct AppointmentAddToggleView: View {
    @Binding var isOn: Bool
    let label: String
    let iconName: String

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.accentColor)
                .frame(width: 25)

            Text(label)
                .foregroundColor(.primary)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 5)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
        )
    }
}

@available(iOS 14.0, *)
struct AppointmentAddPickerView: View {
    @Binding var selection: String
    let label: String
    let options: [String]
    let iconName: String

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.accentColor)
                .frame(width: 25)

            Text(label)
                .foregroundColor(.primary)

            Spacer()

            Picker(label, selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(option)
                }
            }
            .labelsHidden()
            .pickerStyle(MenuPickerStyle())
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 5)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
        )
    }
}
