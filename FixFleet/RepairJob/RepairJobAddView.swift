
import SwiftUI

@available(iOS 14.0, *)
struct RepairJobAddView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var dataStore: OfflineDataStore
    
    @State private var jobTitle: String = ""
    @State private var jobDescription: String = ""
    @State private var vehicleType: String = ""
    @State private var vehicleModel: String = ""
    @State private var vehicleNumber: String = ""
    @State private var lockType: String = ""
    @State private var issueType: String = ""
    @State private var priorityLevel: String = "Medium"
    @State private var status: String = "Pending"
    @State private var createdDate: Date = Date()
    @State private var updatedDate: Date = Date()
    @State private var completionDate: Date? = nil
    @State private var assignedTo: String = ""
    @State private var estimatedHours: Double? = nil
    @State private var actualHours: Double? = nil
    @State private var costEstimate: Double? = nil
    @State private var totalCost: Double? = nil
    @State private var paymentStatus: String = "Pending"
    @State private var customerName: String = ""
    @State private var customerContact: String = ""
    @State private var locationAddress: String = ""
    @State private var notes: String = ""
    @State private var warrantyPeriod: String = "3 Months"
    @State private var paymentMethod: String = "Cash"
    @State private var isUrgent: Bool = false
    @State private var rating: Int = 0
    @State private var followUpRequired: Bool = false
    @State private var reminderDate: Date? = nil
    @State private var remarks: String = ""
    
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    func validateAndSave() {
        var errors: [String] = []
        
        if jobTitle.isEmpty { errors.append("Job Title is missing.") }
        if jobDescription.isEmpty { errors.append("Job Description is missing.") }
        if vehicleType.isEmpty { errors.append("Vehicle Type is missing.") }
        if vehicleModel.isEmpty { errors.append("Vehicle Model is missing.") }
        if vehicleNumber.isEmpty { errors.append("Vehicle Number is missing.") }
        if lockType.isEmpty { errors.append("Lock Type is missing.") }
        if issueType.isEmpty { errors.append("Issue Type is missing.") }
        if assignedTo.isEmpty { errors.append("Assigned Technician is required.") }
        if estimatedHours == nil || estimatedHours! <= 0 { errors.append("Estimated Hours must be positive.") }
        if actualHours == nil || actualHours! < 0 { errors.append("Actual Hours cannot be negative.") }
        if costEstimate == nil || costEstimate! <= 0 { errors.append("Cost Estimate must be positive.") }
        if totalCost == nil || totalCost! < 0 { errors.append("Total Cost cannot be negative.") }
        if customerName.isEmpty { errors.append("Customer Name is required.") }
        if customerContact.isEmpty { errors.append("Customer Contact is missing.") }
        if locationAddress.isEmpty { errors.append("Location Address is missing.") }
        if warrantyPeriod.isEmpty { errors.append("Warranty Period is missing.") }
        if notes.isEmpty { errors.append("Notes are missing.") }
        if remarks.isEmpty { errors.append("Remarks are missing.") }
        
        if errors.isEmpty {
            let newJob = RepairJob(
                id: UUID(),
                jobTitle: jobTitle,
                jobDescription: jobDescription,
                vehicleType: vehicleType,
                vehicleModel: vehicleModel,
                vehicleNumber: vehicleNumber,
                lockType: lockType,
                issueType: issueType,
                priorityLevel: priorityLevel,
                status: status,
                createdDate: createdDate,
                updatedDate: Date(),
                completionDate: completionDate,
                assignedTo: assignedTo,
                estimatedHours: estimatedHours ?? 0.0,
                actualHours: actualHours ?? 0.0,
                costEstimate: costEstimate ?? 0.0,
                totalCost: totalCost ?? 0.0,
                paymentStatus: paymentStatus,
                customerName: customerName,
                customerContact: customerContact,
                locationAddress: locationAddress,
                notes: notes,
                warrantyPeriod: warrantyPeriod,
                paymentMethod: paymentMethod,
                isUrgent: isUrgent,
                rating: rating,
                followUpRequired: followUpRequired,
                reminderDate: reminderDate,
                remarks: remarks
            )
            
            dataStore.addRepairJob(newJob)
            alertMessage = "✅ Success: New Repair Job '\(jobTitle)' added."
            self.presentationMode.wrappedValue.dismiss()
        } else {
            alertMessage = "🚨 Please correct the following errors:\n" + errors.joined(separator: "\n")
        }
        showAlert = true
    }

    var body: some View {
        NavigationView {
            ZStack {
                RepairJobBackgroundColor.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 20) {
                        
                        VStack {
                            RepairJobAddSectionHeaderView(title: "Job Details", iconName: "wrench.and.screwdriver.fill")
                            
                            RepairJobAddFieldView(title: "Job Title (Required)", iconName: "tag.fill", text: $jobTitle)
                            RepairJobAddFieldView(title: "Job Description (Required)", iconName: "doc.text.fill", text: $jobDescription)
                            
                            HStack {
                                Picker("Priority", selection: $priorityLevel) {
                                    Text("High").tag("High")
                                    Text("Medium").tag("Medium")
                                    Text("Low").tag("Low")
                                }
                                .pickerStyle(MenuPickerStyle())
                                .padding(.horizontal)
                                
                                Picker("Status", selection: $status) {
                                    Text("Pending").tag("Pending")
                                    Text("In Progress").tag("In Progress")
                                    Text("Completed").tag("Completed")
                                    Text("Cancelled").tag("Cancelled")
                                }
                                .pickerStyle(MenuPickerStyle())
                                .padding(.horizontal)
                            }
                            
                            RepairJobAddToggleView(title: "Urgent Job?", iconName: "exclamationmark.triangle.fill", isOn: $isUrgent)
                            
                            RepairJobAddOptionalDatePickerView(title: "Completion Date", iconName: "calendar.badge.checkmark", date: $completionDate)
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        
                        VStack {
                            RepairJobAddSectionHeaderView(title: "Vehicle & Lock", iconName: "car.fill")
                            
                            RepairJobAddFieldView(title: "Vehicle Type (Required)", iconName: "truck.box.fill", text: $vehicleType)
                            RepairJobAddFieldView(title: "Vehicle Model (Required)", iconName: "car.on.road.fill", text: $vehicleModel)
                            RepairJobAddFieldView(title: "Vehicle Number (Required)", iconName: "number.square.fill", text: $vehicleNumber)
                            RepairJobAddFieldView(title: "Lock Type (Required)", iconName: "lock.fill", text: $lockType)
                            RepairJobAddFieldView(title: "Issue Type (Required)", iconName: "questionmark.circle.fill", text: $issueType)
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        
                        VStack {
                            RepairJobAddSectionHeaderView(title: "Financials", iconName: "dollarsign.circle.fill")
                            
                            RepairJobAddNumericFieldView(title: "Cost Estimate (Required)", iconName: "sum", value: $costEstimate)
                            RepairJobAddNumericFieldView(title: "Total Cost (Required)", iconName: "cart.fill", value: $totalCost)
                            
                            HStack {
                                Picker("Payment Status", selection: $paymentStatus) {
                                    Text("Pending").tag("Pending")
                                    Text("Paid").tag("Paid")
                                    Text("Partial").tag("Partial")
                                }
                                .pickerStyle(MenuPickerStyle())
                                .padding(.horizontal)
                                
                                Picker("Payment Method", selection: $paymentMethod) {
                                    Text("Cash").tag("Cash")
                                    Text("Card").tag("Card")
                                    Text("Online").tag("Online")
                                }
                                .pickerStyle(MenuPickerStyle())
                                .padding(.horizontal)
                            }
                            
                            RepairJobAddFieldView(title: "Warranty Period (Required)", iconName: "shield.lefthalf.fill", text: $warrantyPeriod)
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        
                        VStack {
                            RepairJobAddSectionHeaderView(title: "Personnel & Location", iconName: "person.2.fill")
                            
                            RepairJobAddFieldView(title: "Customer Name (Required)", iconName: "person.fill", text: $customerName)
                            RepairJobAddFieldView(title: "Customer Contact (Required)", iconName: "phone.fill", text: $customerContact)
                            RepairJobAddFieldView(title: "Assigned To (Required)", iconName: "gearshape.fill", text: $assignedTo)
                            RepairJobAddFieldView(title: "Location Address (Required)", iconName: "map.pin.circle.fill", text: $locationAddress)
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        
                        VStack {
                            RepairJobAddSectionHeaderView(title: "Time & Follow-up", iconName: "clock.fill")
                            
                            RepairJobAddNumericFieldView(title: "Estimated Hours (Required)", iconName: "hourglass.split", value: $estimatedHours)
                            RepairJobAddNumericFieldView(title: "Actual Hours (Required)", iconName: "clock.badge.checkmark.fill", value: $actualHours)
                            
                            RepairJobAddToggleView(title: "Follow-up Required?", iconName: "bell.fill", isOn: $followUpRequired)
                            RepairJobAddOptionalDatePickerView(title: "Reminder Date", iconName: "calendar.badge.plus", date: $reminderDate)
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        
                        VStack {
                            RepairJobAddSectionHeaderView(title: "Notes & Feedback", iconName: "note.text")
                            
                            RepairJobAddFieldView(title: "Notes (Required)", iconName: "pencil.circle.fill", text: $notes)
                            RepairJobAddFieldView(title: "Remarks (Required)", iconName: "hand.thumbsup.fill", text: $remarks)
                            
                            Stepper(value: $rating, in: 0...5) {
                                HStack {
                                    Text("Rating:")
                                    Text(rating.ratingString)
                                        .foregroundColor(.yellow)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 10)
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)

                        Button(action: validateAndSave) {
                            Text("Save Repair Job")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(RepairJobAccentColor)
                                .cornerRadius(15)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 30)

                    }
                    .padding(.top)
                    .padding(.horizontal, 10)
                }
            }
            .navigationTitle("Add New Repair Job")
            .navigationBarItems(leading: Button("Cancel") {
                self.presentationMode.wrappedValue.dismiss()
            })
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Repair Job Status"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
}


@available(iOS 14.0, *)
struct RepairJobAddSectionHeaderView: View {
    let title: String
    let iconName: String

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(RepairJobAccentColor)
            Text(title)
                .font(.headline)
                .foregroundColor(RepairJobAccentColor)
            Spacer()
        }
        .padding(.top, 15)
        .padding(.horizontal)
    }
}

@available(iOS 14.0, *)
struct RepairJobAddFieldView: View {
    let title: String
    let iconName: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .offset(y: 0)
                .animation(.spring())
            
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(RepairJobAccentColor)
                TextField("", text: $text)
                    .textFieldStyle(PlainTextFieldStyle())
            }
            .padding(.top, -10)
            
            Divider()
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
}

@available(iOS 14.0, *)
struct RepairJobAddNumericFieldView: View {
    let title: String
    let iconName: String
    @Binding var value: Double?
    
    @State private var text: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .offset(y: 0)
                .animation(.spring())
            
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(RepairJobAccentColor)
                TextField("", text: $text, onCommit: {
                    value = Double(text)
                })
                .keyboardType(.decimalPad)
                .textFieldStyle(PlainTextFieldStyle())
                .onAppear {
                    if let val = value {
                        text = String(val)
                    }
                }
                .onChange(of: text) { newValue in
                    value = Double(newValue)
                }
            }
            .padding(.top, -10)
            
            Divider()
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
}

@available(iOS 14.0, *)
//struct RepairJobAddIntFieldView: View {
//    let title: String
//    let iconName: String
//    @Binding var value: Int?
//    
//    @State private var text: String = ""
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 5) {
//            Text(title)
//                .font(.caption)
//                .foregroundColor(.secondary)
//                .offset(y: 0)
//                .animation(.spring())
//            
//            HStack {
//                Image(systemName: iconName)
//                    .foregroundColor(RepairJobAccentColor)
//                TextField("", text: $text, onCommit: {
//                    value = Int(text)
//                })
//                .keyboardType(.numberPad)
//                .textFieldStyle(PlainTextFieldStyle())
//                .onAppear {
//                    if let val = value {
//                        text = String(val)
//                    }
//                }
//                .onChange(of: text) { newValue in
//                    if let intVal = Int(newValue) {
//                        value = intVal
//                    } else if newValue.isEmpty {
//                        value = nil
//                    }
//                }
//            }
//            .padding(.top, -10)
//            
//            Divider()
//        }
//        .padding(.horizontal)
//        .padding(.top, 10)
//    }
//}

@available(iOS 14.0, *)
struct RepairJobAddOptionalDatePickerView: View {
    let title: String
    let iconName: String
    @Binding var date: Date?
    @State private var dateValue = Date()
    @State private var isEnabled: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Toggle(isOn: $isEnabled.animation()) {
                    HStack {
                        Image(systemName: iconName)
                            .foregroundColor(RepairJobAccentColor)
                        Text(title)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if isEnabled {
                DatePicker("", selection: $dateValue, displayedComponents: .date)
                    .labelsHidden()
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .transition(.opacity)
                    .onAppear {
                        dateValue = date ?? Date()
                    }
                    .onChange(of: dateValue) { newDate in
                        date = newDate
                    }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .onChange(of: isEnabled) { newValue in
            if newValue {
                date = dateValue
            } else {
                date = nil
            }
        }
    }
}

@available(iOS 14.0, *)
struct RepairJobAddToggleView: View {
    let title: String
    let iconName: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(RepairJobAccentColor)
            Text(title)
                .font(.subheadline)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.horizontal)
        .padding(.vertical, 5)
    }
}

