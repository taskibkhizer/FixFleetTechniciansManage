
import SwiftUI

@available(iOS 14.0, *)
struct TeamMemberAddView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var dataStore: OfflineDataStore
    
    @State private var name: String = ""
    @State private var role: String = ""
    @State private var phoneNumber: String = ""
    @State private var email: String = ""
    @State private var address: String = ""
    @State private var city: String = ""
    @State private var country: String = ""
    @State private var joinDate: Date = Date()
    @State private var experienceYears: String = ""
    @State private var specialization: String = ""
    @State private var shiftTiming: String = ""
    @State private var hourlyRate: String = ""
    @State private var totalJobsDone: String = ""
    @State private var rating: String = ""
    @State private var availabilityStatus: String = "Available"
    @State private var notes: String = ""
    @State private var emergencyContact: String = ""
    @State private var certifications: String = ""
    @State private var lastUpdated: Date = Date()
    @State private var preferredWorkType: String = "On-site"
    @State private var assignedArea: String = ""
    @State private var completedTrainings: String = ""
    @State private var onLeave: Bool = false
    @State private var languagesSpoken: String = ""
    @State private var toolKitID: String = ""
    @State private var safetyClearance: Bool = false
    @State private var remarks: String = ""
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 5) {
                        
                        TeamMemberAddSectionHeaderView(title: "Personal Details", iconName: "person.text.rectangle")
                        
                        Group {
                            TeamMemberAddFieldView(title: "Full Name*", text: $name, iconName: "person.fill")
                            TeamMemberAddFieldView(title: "Role*", text: $role, iconName: "briefcase.fill")
                            TeamMemberAddFieldView(title: "Phone Number*", text: $phoneNumber, iconName: "phone.fill", keyboardType: .phonePad)
                            TeamMemberAddFieldView(title: "Email", text: $email, iconName: "envelope.fill", keyboardType: .emailAddress)
                            TeamMemberAddFieldView(title: "Emergency Contact*", text: $emergencyContact, iconName: "exclamationmark.triangle.fill", keyboardType: .phonePad)
                            TeamMemberAddDatePickerView(title: "Join Date*", date: $joinDate, iconName: "calendar.badge.plus")
                        }
                        
                        TeamMemberAddSectionHeaderView(title: "Job Details", iconName: "wrench.and.screwdriver.fill")
                        
                        Group {
                            TeamMemberAddFieldView(title: "Experience (Years)*", text: $experienceYears, iconName: "chart.bar.fill", keyboardType: .numberPad, isNumber: true)
                            TeamMemberAddFieldView(title: "Hourly Rate*", text: $hourlyRate, iconName: "dollarsign.circle.fill", keyboardType: .decimalPad, isNumber: true)
                            TeamMemberAddFieldView(title: "Total Jobs Done", text: $totalJobsDone, iconName: "list.bullet.rectangle.fill", keyboardType: .numberPad, isNumber: true)
                            TeamMemberAddFieldView(title: "Rating (0.0-5.0)", text: $rating, iconName: "star.fill", keyboardType: .decimalPad, isNumber: true)
                            TeamMemberAddFieldView(title: "Specialization*", text: $specialization, iconName: "target.fill")
                            TeamMemberAddFieldView(title: "Shift Timing", text: $shiftTiming, iconName: "clock.fill")
                            TeamMemberAddFieldView(title: "Preferred Work Type", text: $preferredWorkType, iconName: "arrow.triangle.pull")
                            TeamMemberAddFieldView(title: "Assigned Area", text: $assignedArea, iconName: "map.fill")
                            TeamMemberAddFieldView(title: "Tool Kit ID", text: $toolKitID, iconName: "hammer.fill")
                        }
                        
                        TeamMemberAddSectionHeaderView(title: "Status & Admin", iconName: "doc.text.fill")
                        
                        Group {
                            TeamMemberAddFieldView(title: "Availability Status", text: $availabilityStatus, iconName: "waveform.circle.fill")
                            TeamMemberAddFieldView(title: "Completed Trainings", text: $completedTrainings, iconName: "graduationcap.fill", keyboardType: .numberPad, isNumber: true)
                            TeamMemberAddFieldView(title: "Languages Spoken (Comma Separated)", text: $languagesSpoken, iconName: "globe")
                            TeamMemberAddToggleView(title: "On Leave", isOn: $onLeave)
                            TeamMemberAddToggleView(title: "Safety Clearance", isOn: $safetyClearance)
                            TeamMemberAddDatePickerView(title: "Last Updated", date: $lastUpdated, iconName: "calendar.badge.clock")
                            TeamMemberAddTextAreaView(title: "Certifications", text: $certifications)
                            TeamMemberAddTextAreaView(title: "Notes", text: $notes)
                            TeamMemberAddTextAreaView(title: "Remarks", text: $remarks)
                        }
                        
                        TeamMemberAddSectionHeaderView(title: "Location", iconName: "location.fill")
                        
                        Group {
                            TeamMemberAddFieldView(title: "Address*", text: $address, iconName: "house.fill")
                            TeamMemberAddFieldView(title: "City*", text: $city, iconName: "building.2.fill")
                            TeamMemberAddFieldView(title: "Country*", text: $country, iconName: "flag.fill")
                        }
                        
                        Button(action: saveTeamMember) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Team Member")
                            }
                            .font(.headline)
                            .foregroundColor(Color.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green)
                            .cornerRadius(10)
                            .shadow(radius: 5)
                        }
                        .padding(.top, 20)
                        .padding(.horizontal)
                        
                    }.padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("New Team Member")
            .navigationBarItems(leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
            .alert(isPresented: $showAlert) {
                Alert(title: Text("Validation Status"), message: Text(alertMessage), dismissButton: .default(Text("OK"), action: {
                    if !alertMessage.contains("Error") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }))
            }
        }
    }
    
    private func saveTeamMember() {
        var errors: [String] = []
        
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Name is required.") }
        if role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Role is required.") }
        if phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Phone Number is required.") }
        if emergencyContact.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Emergency Contact is required.") }
        if address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Address is required.") }
        if city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("City is required.") }
        if country.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Country is required.") }
        if experienceYears.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || Double(experienceYears) == nil { errors.append("Experience Years must be a valid number.") }
        if hourlyRate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || Double(hourlyRate) == nil { errors.append("Hourly Rate must be a valid number.") }
        if specialization.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { errors.append("Specialization is required.") }
        
        if !totalJobsDone.isEmpty && Int(totalJobsDone) == nil { errors.append("Total Jobs Done must be a whole number.") }
        if !rating.isEmpty && Double(rating) == nil { errors.append("Rating must be a valid decimal number.") }
        if let currentRating = Double(rating), currentRating < 0.0 || currentRating > 5.0 { errors.append("Rating must be between 0.0 and 5.0.") }
        if !completedTrainings.isEmpty && Int(completedTrainings) == nil { errors.append("Completed Trainings must be a whole number.") }
        
        if errors.isEmpty {
            let newMember = TeamMember(
                id: UUID(),
                name: name,
                role: role,
                phoneNumber: phoneNumber,
                email: email,
                address: address,
                city: city,
                country: country,
                joinDate: joinDate,
                experienceYears: Int(experienceYears) ?? 0,
                specialization: specialization,
                shiftTiming: shiftTiming,
                hourlyRate: Double(hourlyRate) ?? 0.0,
                totalJobsDone: Int(totalJobsDone) ?? 0,
                rating: Double(rating) ?? 0.0,
                availabilityStatus: availabilityStatus,
                notes: notes,
                emergencyContact: emergencyContact,
                certifications: certifications.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) },
                lastUpdated: lastUpdated,
                preferredWorkType: preferredWorkType,
                assignedArea: assignedArea,
                completedTrainings: Int(completedTrainings) ?? 0,
                onLeave: onLeave,
                languagesSpoken: languagesSpoken.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) },
                toolKitID: toolKitID,
                safetyClearance: safetyClearance,
                remarks: remarks
            )
            
            dataStore.addTeamMember(newMember)
            alertMessage = "✅ Team Member **\(name)** successfully added!"
            showAlert = true
        } else {
            alertMessage = "⚠️ **Error!** Please correct the following issues:\n\n" + errors.joined(separator: "\n- ")
            showAlert = true
        }
    }
}
