//
//  SettingsView.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftUI
import SwiftData

struct SettingsView: View {
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var settings = SettingsStore()
    
    let user: User
    
    @State private var name: String
    @State private var heightText: String
    @State private var weightText: String
    @State private var level: ExperienceLevel
    
    init(user: User){
        self.user = user
        _name = State(initialValue: user.name)
        _heightText = State(initialValue: String(user.height))
        _weightText = State(initialValue: String(user.weight))
        _level = State(initialValue: user.level)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    Picker("Language", selection: $settings.lang){
                        ForEach(Lang.allCases, id: \.self) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                }
                
                Section("Routing Algorithm") {
                    Picker("Algorithmus", selection: $settings.algorithmType) {
                        ForEach(AlgorithmType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }
                
                Section("User") {
                    TextField("Name", text: $name)
                    TextField("Height (cm)", text: $heightText)
                        .keyboardType(.numberPad)
                    TextField("Weight (kg)", text: $weightText)
                        .keyboardType(.numberPad)
                    Picker("Experience Level", selection: $level) {
                        ForEach(ExperienceLevel.allCases, id: \.self) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                    
                }
                
                Button {
                    saveUser()
                } label: {
                    Text("Save")
                        .bold()
                }
                .disabled(!isValid())
                
            }
            .navigationTitle("Settings")
        }
    }
    
    private func isValid () -> Bool {
        return true
    }
    
    private func saveUser() {
        
    }
}

#Preview {
    SettingsView(user: User(
        name: "Test",
        weight: 70,
        height: 180,
        level: .beginner
    ))
}
