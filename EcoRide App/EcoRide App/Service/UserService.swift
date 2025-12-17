//
//  UserService.swift
//  EcoRide App
//
//  Created by Linus on 11.12.25.
//
import Foundation

final class UserService {
    
    static let service = UserService()
    
    private let defaults: UserDefaults
    private let userKey = "user_profile"
    
    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }
    
    var hasUser: Bool {
        loadUser() != nil
    }
    
    
    //MARK: - User Functions
    
    func loadUser() -> User? {
        guard
            let data = defaults.data(forKey: userKey)
        else {
            return nil
        }
        
        do {
            let user = try JSONDecoder().decode(User.self, from: data)
            return user
        } catch {
            print("Failed to load User: \(error)")
            return nil
        }
    }
    
    func saveUser(_ profile: User) {
        
        do {
            let user = try JSONEncoder().encode(profile)
            defaults.set(profile, forKey: userKey)
        } catch {
            print("Failed to saver User: \(error)")
        }
    }
    
    func deleteUser(){
        defaults.removeObject(forKey: userKey)
    }
}
