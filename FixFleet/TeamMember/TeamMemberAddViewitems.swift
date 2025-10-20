
import SwiftUI

@available(iOS 14.0, *)
struct TeamMemberAddFieldView: View {
    let title: String
    @Binding var text: String
    let iconName: String
    var keyboardType: UIKeyboardType = .default
    var isNumber: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(Color(.secondaryLabel))
            
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(Color.blue)
                
                TextField("", text: $text)
                    .keyboardType(keyboardType)
                    .foregroundColor(Color(.label))
                
                if !text.isEmpty {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color(.systemGray))
                        .onTapGesture {
                            text = ""
                        }
                }
            }
            .padding(.bottom, 8)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(.systemGray4)),
                alignment: .bottom
            )
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

@available(iOS 14.0, *)
struct TeamMemberAddDatePickerView: View {
    let title: String
    @Binding var date: Date
    let iconName: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(Color(.secondaryLabel))
            
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(Color.blue)
                
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                
                Spacer()
            }
            .padding(.bottom, 8)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(.systemGray4)),
                alignment: .bottom
            )
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

@available(iOS 14.0, *)
struct TeamMemberAddSectionHeaderView: View {
    let title: String
    let iconName: String
    
    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(Color.white)
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(Color.white)
            Spacer()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 15)
        .background(Color.blue.opacity(0.85))
        .cornerRadius(10)
        .padding(.top, 15)
    }
}

@available(iOS 14.0, *)
struct TeamMemberAddToggleView: View {
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: isOn ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isOn ? Color.green : Color.red)
            Text(title)
                .font(.body)
                .foregroundColor(Color(.label))
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .accentColor(Color.blue)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

@available(iOS 14.0, *)
struct TeamMemberAddTextAreaView: View {
    let title: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(Color(.secondaryLabel))
            
            TextEditor(text: $text)
                .frame(minHeight: 80, maxHeight: 150)
                .overlay(
                    RoundedRectangle(cornerRadius: 8).stroke(Color(.systemGray4), lineWidth: 1)
                )
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}


