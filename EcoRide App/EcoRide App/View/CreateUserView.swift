//
//  CreateUserView.swift
//  EcoRide App
//
//  Created by Linus on 10.12.25.
//
import SwiftUI

struct CreateUserView: View {
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var userStore: UserStore
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $userStore.name)
                TextField("Height", value: $userStore.height, format: .number)
                    .keyboardType(.numberPad)
                TextField("Weight", value: $userStore.weight, format: .number)
                    .keyboardType(.numberPad)
                Picker("Experience", selection: $userStore.level){
                    ForEach(ExperienceLevel.allCases, id: \.self){ level in
                        Text(level.displayName).tag(level)
                    }
                }
                
                Button{
                    userStore.save()
                    dismiss()
                } label: {
                    Text("Save")
                        .bold()
                }
                .disabled(!isValid())
                .buttonStyle(.plain)
                .frame(height: 64)
                .frame(maxWidth: .infinity)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding()
                
            }
            .navigationTitle("Create A User")
        }
    }
    
    //MARK: - Helpers
    
    private func isValid() -> Bool {
        // Validate actual values, not Bindings
        let nameValid = !userStore.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let heightValid = userStore.height > 0
        let weightValid = userStore.weight > 0
        return nameValid && heightValid && weightValid
    }
    
}
