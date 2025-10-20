
import SwiftUI

@available(iOS 14.0, *)
struct CustomerAddView: View {
    @EnvironmentObject var store: OfflineDataStore
    @Binding var isPresented: Bool
    @Environment(\.presentationMode) var presentationMode

    @State private var name = ""
    @State private var phoneNumber = ""
    @State private var email = ""
    @State private var address = ""
    @State private var city = ""
    @State private var postalCode = ""
    @State private var country = ""
    @State private var vehicleMake = ""
    @State private var vehicleModel = ""
    @State private var vehicleYear = ""
    @State private var vehicleNumber = ""
    @State private var preferredLockType = ""
    @State private var lastServiceDate: Date? = Date()
    @State private var totalVisits = ""
    @State private var totalSpent = ""
    @State private var loyaltyPoints = ""
    @State private var accountStatus = "Active"
    @State private var feedback = ""
    @State private var reminderPreference = true
    @State private var contactNotes = ""
    @State private var referredBy = ""
    @State private var hasWarranty = false
    @State private var privacyConsent = true
    @State private var preferredTechnician = ""
    @State private var emergencyContact = ""
    @State private var reminderDate: Date? = Date()
    
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    
    private let accountStatusOptions = ["Active", "Inactive", "Suspended"]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    CustomerAddSectionHeaderView(title: "Personal & Contact", icon: "person.text.rectangle")
                    CustomerAddFieldView(placeholder: "Full Name", text: $name, icon: "person.fill")
                    CustomerAddFieldView(placeholder: "Phone Number", text: $phoneNumber, icon: "phone.fill", keyboardType: .phonePad)
                    CustomerAddFieldView(placeholder: "Email Address", text: $email, icon: "envelope.fill", keyboardType: .emailAddress)
                    CustomerAddFieldView(placeholder: "Emergency Contact", text: $emergencyContact, icon: "exclamationmark.bubble.fill", keyboardType: .phonePad)
                    CustomerAddFieldView(placeholder: "Address", text: $address, icon: "house.fill")
                    CustomerAddFieldView(placeholder: "City", text: $city, icon: "building.2.fill")
                    CustomerAddFieldView(placeholder: "Postal Code", text: $postalCode, icon: "number", keyboardType: .numberPad)
                    CustomerAddFieldView(placeholder: "Country", text: $country, icon: "globe")
                    CustomerAddFieldView(placeholder: "Contact Notes", text: $contactNotes, icon: "note.text")


                    CustomerAddSectionHeaderView(title: "Vehicle & Lock Details", icon: "car.fill")
                    CustomerAddFieldView(placeholder: "Vehicle Make", text: $vehicleMake, icon: "wrench.and.screwdriver")
                    CustomerAddFieldView(placeholder: "Vehicle Model", text: $vehicleModel, icon: "car.2")
                    CustomerAddFieldView(placeholder: "Vehicle Year", text: $vehicleYear, icon: "calendar", keyboardType: .numberPad)
                    CustomerAddFieldView(placeholder: "Vehicle Number", text: $vehicleNumber, icon: "textformat.123")
                    CustomerAddFieldView(placeholder: "Preferred Lock Type", text: $preferredLockType, icon: "lock.fill")

                    CustomerAddSectionHeaderView(title: "Service, Financials & Team", icon: "briefcase.fill")
                    CustomerAddPickerView(title: "Account Status", selection: $accountStatus, options: accountStatusOptions)
                    CustomerAddDatePickerView(title: "Last Service Date", date: $lastServiceDate)
                    CustomerAddFieldView(placeholder: "Total Visits", text: $totalVisits, icon: "arrow.triangle.2.circlepath", keyboardType: .numberPad)
                    CustomerAddFieldView(placeholder: "Total Spent (PKR)", text: $totalSpent, icon: "dollarsign.circle", keyboardType: .decimalPad)
                    CustomerAddFieldView(placeholder: "Loyalty Points", text: $loyaltyPoints, icon: "star", keyboardType: .numberPad)
                    CustomerAddFieldView(placeholder: "Preferred Technician", text: $preferredTechnician, icon: "hammer.fill")
                    CustomerAddFieldView(placeholder: "Referred By", text: $referredBy, icon: "person.2.fill")

                    CustomerAddSectionHeaderView(title: "Policies & Feedback", icon: "gearshape.fill")
                    CustomerAddToggleView(title: "Has Warranty", isOn: $hasWarranty, icon: "checkmark.seal.fill", color: .green)
                    CustomerAddToggleView(title: "Privacy Consent Given", isOn: $privacyConsent, icon: "hand.raised.fill", color: .blue)
                    CustomerAddToggleView(title: "Reminder Preference", isOn: $reminderPreference, icon: "bell.fill", color: Color(red: 0.5, green: 0.3, blue: 0.8))
                    if reminderPreference {
                        CustomerAddDatePickerView(title: "Next Reminder Date", date: $reminderDate)
                    }
                    CustomerAddFieldView(placeholder: "Feedback", text: $feedback, icon: "text.bubble.fill")

                }
                .padding()
            }
            .background(Color(UIColor.systemGray6))
            .navigationTitle("New Customer")
            .navigationBarItems(
                leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() },
                trailing: Button("Save", action: validateAndSave)
            )
            .alert(isPresented: $showAlert) {
                Alert(title: Text(alertTitle), message: Text(alertMessage), dismissButton: .default(Text("OK")) {
                    if alertTitle == "Success!" {
                        presentationMode.wrappedValue.dismiss()
                    }
                })
            }
        }
    }
    
    private func validateAndSave() {
        var errors: [String] = []

        if name.isEmpty { errors.append("Full Name is required.") }
        if phoneNumber.isEmpty { errors.append("Phone Number is required.") }
        if email.isEmpty || !email.contains("@") { errors.append("A valid Email is required.") }
        if vehicleMake.isEmpty { errors.append("Vehicle Make is required.") }
        if vehicleModel.isEmpty { errors.append("Vehicle Model is required.") }
        
        let currentYear = Calendar.current.component(.year, from: Date())
        if let year = Int(vehicleYear), !(1900...currentYear + 1).contains(year) {
            errors.append("Enter a valid Vehicle Year.")
        } else if Int(vehicleYear) == nil || vehicleYear.isEmpty {
            errors.append("Vehicle Year must be a number.")
        }
        
        if totalVisits.isEmpty || Int(totalVisits) == nil {
             errors.append("Total Visits must be a number.")
        }
        if totalSpent.isEmpty || Double(totalSpent) == nil {
             errors.append("Total Spent must be a number.")
        }
        if loyaltyPoints.isEmpty || Int(loyaltyPoints) == nil {
             errors.append("Loyalty Points must be a number.")
        }
        
        if !errors.isEmpty {
            alertTitle = "Validation Error"
            alertMessage = errors.joined(separator: "\n")
            showAlert = true
        } else {
            let newCustomer = Customer(
                id: UUID(),
                name: name,
                phoneNumber: phoneNumber,
                email: email,
                address: address,
                city: city,
                postalCode: postalCode,
                country: country,
                vehicleMake: vehicleMake,
                vehicleModel: vehicleModel,
                vehicleYear: Int(vehicleYear) ?? 0,
                vehicleNumber: vehicleNumber,
                preferredLockType: preferredLockType,
                lastServiceDate: lastServiceDate,
                totalVisits: Int(totalVisits) ?? 0,
                totalSpent: Double(totalSpent) ?? 0.0,
                loyaltyPoints: Int(loyaltyPoints) ?? 0,
                accountStatus: accountStatus,
                feedback: feedback,
                createdDate: Date(),
                updatedDate: Date(),
                reminderPreference: reminderPreference,
                contactNotes: contactNotes,
                referredBy: referredBy,
                hasWarranty: hasWarranty,
                privacyConsent: privacyConsent,
                preferredTechnician: preferredTechnician,
                emergencyContact: emergencyContact,
                reminderDate: reminderDate
            )
            store.addCustomer(newCustomer)
            alertTitle = "Success!"
            alertMessage = "Customer '\(name)' has been saved."
            showAlert = true
        }
    }
}

@available(iOS 14.0, *)
struct CustomerAddFieldView: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        ZStack(alignment: .leading) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.gray)
                    .frame(width: 20)
                            
                Spacer()
            }
            .padding(.horizontal)
            
            HStack {
                Image(systemName: icon).opacity(0)
                    .frame(width: 20)
                    .padding(.trailing, 4)
                
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .autocapitalization(keyboardType == .emailAddress ? .none : .words)
                    .disableAutocorrection(keyboardType == .emailAddress)
            }
            .padding(.horizontal)

        }
        .padding(.vertical, 10)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(8)
        .animation(.spring(response: 0.2, dampingFraction: 0.5))
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

@available(iOS 14.0, *)
struct CustomerAddSectionHeaderView: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
            Spacer()
        }
        .foregroundColor(.secondary)
        .padding(.top, 10)
    }
}

@available(iOS 14.0, *)
struct CustomerAddDatePickerView: View {
    let title: String
    @Binding var date: Date?
    
    private var binding: Binding<Date> {
        Binding<Date>(
            get: { self.date ?? Date() },
            set: { self.date = $0 }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
             Text(title)
                 .font(.caption)
                 .foregroundColor(.accentColor)
             DatePicker("", selection: binding, displayedComponents: .date)
                 .labelsHidden()
         }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

@available(iOS 14.0, *)
struct CustomerAddToggleView: View {
    let title: String
    @Binding var isOn: Bool
    let icon: String
    let color: Color

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
            }
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

@available(iOS 14.0, *)
struct CustomerAddPickerView: View {
    let title: String
    @Binding var selection: String
    let options: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.accentColor)
            Picker(title, selection: $selection) {
                ForEach(options, id: \.self) {
                    Text($0)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
