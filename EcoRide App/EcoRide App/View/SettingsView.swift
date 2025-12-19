//
//  SettingsView.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftUI
import SwiftData

struct SettingsView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject var userStore: UserStore
    
    @StateObject private var settings = SettingsStore()
    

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
                    TextField("Name", text: $userStore.name)
                    TextField("Height (cm)", value: $userStore.height, format: .number)
                        .keyboardType(.numberPad)
                    TextField("Weight (kg)", value: $userStore.weight, format: .number)
                        .keyboardType(.numberPad)
                    Picker("Experience Level", selection: $userStore.level) {
                        ForEach(ExperienceLevel.allCases, id: \.self) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                    
                }
                
                Button {
                    saveUser()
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
            .navigationTitle("Settings")
        }
    }
    
    private func isValid () -> Bool {
        let nameValid = !userStore.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let heightValid = userStore.height > 0
        let weightValid = userStore.weight > 0
        return nameValid && heightValid && weightValid
    }
    
    private func saveUser() {
        
    }
}

#Preview {
    
}
