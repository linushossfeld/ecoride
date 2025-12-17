//
//  CreateUserView.swift
//  EcoRide App
//
//  Created by Linus on 10.12.25.
//
import SwiftUI

struct CreateUserView: View {
    
    @Environment(\.dismiss) var dismiss
    
    @AppStorage
    
    @State private var name = ""
    @State private var weightText = ""
    @State private var heightText = ""
    @State private var level : ExperienceLevel = .beginner
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Height", text: $heightText)
                    .keyboardType(.numberPad)
                TextField("Weight", text: $weightText)
                    .keyboardType(.numberPad)
                Picker("Experience", selection: $level){
                    ForEach(ExperienceLevel.allCases, id: \.self){ level in
                        Text(level.DisplayName).tag(level)
                    }
                }
                
                Button{
                    saveUser()
                } label: {
                    Text("Save")
                        .bold()
                }
                .disabled(!isValid())
                
            }
            .navigationTitle("Create User")
        }
    }
    
    //MARK: - Helpers
    
    private func isValid() -> Bool {
        if  name.isEmpty ||
            heightText.isEmpty ||
            weightText.isEmpty {
            return false
        }
        return true
    }
    
    
    private func saveUser() {
        guard
            let weight = Int(weightText),
            let height = Int(heightText)
        else {
            return
        }
            
        let newUser = User(
            name: name,
            weight: weight,
            height: height,
            level: level
            )
        
        context.insert(newUser)
        try? context.save()
        dismiss()
    }
    
    
    
}
