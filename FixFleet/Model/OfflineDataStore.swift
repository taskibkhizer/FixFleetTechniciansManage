
import Foundation

final class OfflineDataStore: ObservableObject {
    
    @Published var repairJobs: [RepairJob] = []
    @Published var customers: [Customer] = []
    @Published var teamMembers: [TeamMember] = []
    @Published var parts: [PartItem] = []
    @Published var appointments: [Appointment] = []
    @Published var incomes: [IncomeRecord] = []
    
    private let defaults = UserDefaults.standard
    
    init() {
        loadAllData()
        createDummyData()
    }
    
    private func saveData<T: Codable>(_ data: [T], key: String) {
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: key)
        }
    }
    
    private func loadData<T: Codable>(key: String, type: [T].Type) -> [T] {
        if let saved = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode(type, from: saved) {
            return decoded
        }
        return []
    }
    
    private func loadAllData() {
        repairJobs = loadData(key: "repairJobs", type: [RepairJob].self)
        customers = loadData(key: "customers", type: [Customer].self)
        teamMembers = loadData(key: "teamMembers", type: [TeamMember].self)
        parts = loadData(key: "parts", type: [PartItem].self)
        appointments = loadData(key: "appointments", type: [Appointment].self)
        incomes = loadData(key: "incomes", type: [IncomeRecord].self)
    }
    
    private func saveAllData() {
        saveData(repairJobs, key: "repairJobs")
        saveData(customers, key: "customers")
        saveData(teamMembers, key: "teamMembers")
        saveData(parts, key: "parts")
        saveData(appointments, key: "appointments")
        saveData(incomes, key: "incomes")
    }
    
    // MARK: - Add Functions
    func addRepairJob(_ job: RepairJob) {
        repairJobs.append(job)
        saveData(repairJobs, key: "repairJobs")
    }
    
    func addCustomer(_ customer: Customer) {
        customers.append(customer)
        saveData(customers, key: "customers")
    }
    
    func addTeamMember(_ member: TeamMember) {
        teamMembers.append(member)
        saveData(teamMembers, key: "teamMembers")
    }
    
    func addPart(_ part: PartItem) {
        parts.append(part)
        saveData(parts, key: "parts")
    }
    
    func addAppointment(_ appointment: Appointment) {
        appointments.append(appointment)
        saveData(appointments, key: "appointments")
    }
    
    func addIncome(_ income: IncomeRecord) {
        incomes.append(income)
        saveData(incomes, key: "incomes")
    }
    
    // MARK: - Delete Functions
    func deleteRepairJob(_ job: RepairJob) {
        repairJobs.removeAll { $0.id == job.id }
        saveData(repairJobs, key: "repairJobs")
    }
    
    func deleteCustomer(_ customer: Customer) {
        customers.removeAll { $0.id == customer.id }
        saveData(customers, key: "customers")
    }
    
    func deleteTeamMember(_ member: TeamMember) {
        teamMembers.removeAll { $0.id == member.id }
        saveData(teamMembers, key: "teamMembers")
    }
    
    func deletePart(_ part: PartItem) {
        parts.removeAll { $0.id == part.id }
        saveData(parts, key: "parts")
    }
    
    func deleteAppointment(_ appointment: Appointment) {
        appointments.removeAll { $0.id == appointment.id }
        saveData(appointments, key: "appointments")
    }
    
    func deleteIncome(_ income: IncomeRecord) {
        incomes.removeAll { $0.id == income.id }
        saveData(incomes, key: "incomes")
    }
    
    private func createDummyData() {
        
        let now = Date()
        
        repairJobs = [
            RepairJob(
                id: UUID(),
                jobTitle: "Front Door Lock Replacement",
                jobDescription: "Replace broken car lock mechanism.",
                vehicleType: "Car",
                vehicleModel: "Toyota Corolla",
                vehicleNumber: "LEA-1234",
                lockType: "Central Lock",
                issueType: "Mechanical Failure",
                priorityLevel: "High",
                status: "Completed",
                createdDate: now,
                updatedDate: now,
                completionDate: now,
                assignedTo: "Ali Raza",
                estimatedHours: 2.5,
                actualHours: 2.0,
                costEstimate: 5000,
                totalCost: 4800,
                paymentStatus: "Paid",
                customerName: "Ahmed Khan",
                customerContact: "03001234567",
                locationAddress: "Layyah City, Punjab",
                notes: "Lock replaced successfully.",
                warrantyPeriod: "6 Months",
                paymentMethod: "Cash",
                isUrgent: true,
                rating: 5,
                followUpRequired: false,
                reminderDate: now,
                remarks: "Excellent work"
            )
        ]
        
        // Customers
        customers = [
            Customer(
                id: UUID(),
                name: "Ahmed Khan",
                phoneNumber: "03001234567",
                email: "ahmed@example.com",
                address: "Main Bazaar, Layyah",
                city: "Layyah",
                postalCode: "31200",
                country: "Pakistan",
                vehicleMake: "Toyota",
                vehicleModel: "Corolla",
                vehicleYear: 2019,
                vehicleNumber: "LEA-1234",
                preferredLockType: "Central Lock",
                lastServiceDate: now,
                totalVisits: 3,
                totalSpent: 14000,
                loyaltyPoints: 50,
                accountStatus: "Active",
                feedback: "Great service",
                createdDate: now,
                updatedDate: now,
                reminderPreference: true,
                contactNotes: "Prefers WhatsApp contact",
                referredBy: "Bilal",
                hasWarranty: true,
                privacyConsent: true,
                preferredTechnician: "Ali Raza",
                emergencyContact: "03123456789",
                reminderDate: now
            )
        ]
        
        // Team Members
        teamMembers = [
            TeamMember(
                id: UUID(),
                name: "Ali Raza",
                role: "Technician",
                phoneNumber: "03014567890",
                email: "ali@example.com",
                address: "Model Town, Layyah",
                city: "Layyah",
                country: "Pakistan",
                joinDate: now,
                experienceYears: 5,
                specialization: "Lock System Repair",
                shiftTiming: "9 AM - 5 PM",
                hourlyRate: 800,
                totalJobsDone: 120,
                rating: 4.8,
                availabilityStatus: "Available",
                notes: "Reliable and punctual",
                emergencyContact: "03127891234",
                certifications: ["Certified Locksmith", "Safety Training"],
                lastUpdated: now,
                preferredWorkType: "On-site",
                assignedArea: "Layyah City",
                completedTrainings: 3,
                onLeave: false,
                languagesSpoken: ["Urdu", "English"],
                toolKitID: "TK-0456",
                safetyClearance: true,
                remarks: "Excellent worker"
            )
        ]
        
        // Parts
        parts = [
            PartItem(
                id: UUID(),
                name: "Door Lock Cylinder",
                partNumber: "DL-1001",
                category: "Lock System",
                manufacturer: "AutoTech",
                modelCompatibility: "Toyota Corolla 2018-2022",
                quantityInStock: 15,
                reorderLevel: 5,
                reorderQuantity: 20,
                unitPrice: 2500,
                supplierName: "AutoMart Layyah",
                supplierContact: "03019876543",
                locationRack: "Rack A1",
                purchaseDate: now,
                warrantyExpiry: now.addingTimeInterval(86400*180),
                notes: "High demand item",
                batchNumber: "B-001",
                barcode: "123456789012",
                condition: "New",
                addedBy: "Admin",
                lastUpdated: now,
                isAvailable: true,
                minimumRequired: 10,
                costPrice: 2000,
                markupPercentage: 25,
                salePrice: 2500,
                partDescription: "Fits most Toyota models"
            )
        ]
        
        // Appointments
        appointments = [
            Appointment(
                id: UUID(),
                title: "Lock Replacement Appointment",
                appointmentDate: now,
                appointmentTime: "10:00 AM",
                durationMinutes: 120,
                customerName: "Ahmed Khan",
                contactNumber: "03001234567",
                locationAddress: "Main Bazaar, Layyah",
                vehicleModel: "Toyota Corolla",
                serviceType: "Lock Replacement",
                technicianName: "Ali Raza",
                priority: "High",
                status: "Scheduled",
                createdDate: now,
                updatedDate: now,
                notes: "Customer prefers morning slot",
                reminderEnabled: true,
                reminderDate: now,
                recurring: false,
                recurringIntervalDays: 0,
                paymentStatus: "Pending",
                costEstimate: 5000,
                confirmationCode: "APPT-001",
                requiresParts: true,
                additionalInstructions: "Bring replacement lock",
                followUpDate: now.addingTimeInterval(86400*7),
                feedback: ""
            )
        ]
        
        // Incomes
        incomes = [
            IncomeRecord(
                id: UUID(),
                title: "Lock Replacement Service",
                amount: 4800,
                date: now,
                paymentMethod: "Cash",
                category: "Service Income",
                source: "Customer Payment",
                description: "Received payment for door lock replacement",
                receivedBy: "Ali Raza",
                recordedBy: "Admin",
                receiptNumber: "REC-001",
                referenceNumber: "REF-001",
                taxAmount: 200,
                discountAmount: 0,
                netAmount: 4800,
                transactionType: "Credit",
                accountName: "Workshop Account",
                remarks: "Payment completed",
                location: "Layyah",
                verified: true,
                depositDate: now,
                associatedProject: "Lock Repair Job",
                paymentStatus: "Paid",
                currency: "PKR",
                paymentReference: "PAY-123",
                addedDate: now,
                updatedDate: now,
                notes: "Full payment received"
            )
        ]
        
        saveAllData()
    }
}

struct RepairJob: Identifiable, Codable, Hashable {
    var id: UUID
    var jobTitle: String
    var jobDescription: String
    var vehicleType: String
    var vehicleModel: String
    var vehicleNumber: String
    var lockType: String
    var issueType: String
    var priorityLevel: String
    var status: String
    var createdDate: Date
    var updatedDate: Date
    var completionDate: Date?
    var assignedTo: String
    var estimatedHours: Double
    var actualHours: Double
    var costEstimate: Double
    var totalCost: Double
    var paymentStatus: String
    var customerName: String
    var customerContact: String
    var locationAddress: String
    var notes: String
    var warrantyPeriod: String
    var paymentMethod: String
    var isUrgent: Bool
    var rating: Int
    var followUpRequired: Bool
    var reminderDate: Date?
    var remarks: String
}

// MARK: - Customer Model
struct Customer: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var phoneNumber: String
    var email: String
    var address: String
    var city: String
    var postalCode: String
    var country: String
    var vehicleMake: String
    var vehicleModel: String
    var vehicleYear: Int
    var vehicleNumber: String
    var preferredLockType: String
    var lastServiceDate: Date?
    var totalVisits: Int
    var totalSpent: Double
    var loyaltyPoints: Int
    var accountStatus: String
    var feedback: String
    var createdDate: Date
    var updatedDate: Date
    var reminderPreference: Bool
    var contactNotes: String
    var referredBy: String
    var hasWarranty: Bool
    var privacyConsent: Bool
    var preferredTechnician: String
    var emergencyContact: String
    var reminderDate: Date?
}

struct TeamMember: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var role: String
    var phoneNumber: String
    var email: String
    var address: String
    var city: String
    var country: String
    var joinDate: Date
    var experienceYears: Int
    var specialization: String
    var shiftTiming: String
    var hourlyRate: Double
    var totalJobsDone: Int
    var rating: Double
    var availabilityStatus: String
    var notes: String
    var emergencyContact: String
    var certifications: [String]
    var lastUpdated: Date
    var preferredWorkType: String
    var assignedArea: String
    var completedTrainings: Int
    var onLeave: Bool
    var languagesSpoken: [String]
    var toolKitID: String
    var safetyClearance: Bool
    var remarks: String
}

// MARK: - Part & Inventory Model
struct PartItem: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var partNumber: String
    var category: String
    var manufacturer: String
    var modelCompatibility: String
    var quantityInStock: Int
    var reorderLevel: Int
    var reorderQuantity: Int
    var unitPrice: Double
    var supplierName: String
    var supplierContact: String
    var locationRack: String
    var purchaseDate: Date
    var warrantyExpiry: Date?
    var notes: String
    var batchNumber: String
    var barcode: String
    var condition: String
    var addedBy: String
    var lastUpdated: Date
    var isAvailable: Bool
    var minimumRequired: Int
    var costPrice: Double
    var markupPercentage: Double
    var salePrice: Double
    var partDescription: String
}

struct Appointment: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var appointmentDate: Date
    var appointmentTime: String
    var durationMinutes: Int
    var customerName: String
    var contactNumber: String
    var locationAddress: String
    var vehicleModel: String
    var serviceType: String
    var technicianName: String
    var priority: String
    var status: String
    var createdDate: Date
    var updatedDate: Date
    var notes: String
    var reminderEnabled: Bool
    var reminderDate: Date?
    var recurring: Bool
    var recurringIntervalDays: Int
    var paymentStatus: String
    var costEstimate: Double
    var confirmationCode: String
    var requiresParts: Bool
    var additionalInstructions: String
    var followUpDate: Date?
    var feedback: String
}

struct IncomeRecord: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var amount: Double
    var date: Date
    var paymentMethod: String
    var category: String
    var source: String
    var description: String
    var receivedBy: String
    var recordedBy: String
    var receiptNumber: String
    var referenceNumber: String
    var taxAmount: Double
    var discountAmount: Double
    var netAmount: Double
    var transactionType: String
    var accountName: String
    var remarks: String
    var location: String
    var verified: Bool
    var depositDate: Date?
    var associatedProject: String
    var paymentStatus: String
    var currency: String
    var paymentReference: String
    var addedDate: Date
    var updatedDate: Date
    var notes: String
}
