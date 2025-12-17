//
//  UserStore.swift
//  EcoRide App
//
//  Created by Linus on 11.12.25.
//
import Foundation
import Combine

final class UserStore: ObservableObject {
    
    @Published var name: String = ""
    @Published var weight: Int = 0
    @Published var height: Int = 0
    @Published var level: ExperienceLevel = .beginner
    
    private let service: UserService
    
    init(service: UserService = .service) {
        self.service = service
        load()
    }
    
    var hasUser: Bool {
        service.hasUser
    }
    
    
    func load(){
        guard let user = service.loadUser()
        else {
            print("Error loading from Storage")
            return
        }
        
        name = user.name
        weight = user.weight
        height = user.height
        level = user.level
        
    }
    
    func makeProfile() -> User {
        User(
            name: name,
            height: height,
            weight: weight,
            level: level
        )
    }
    
    func save(){
        let user = makeProfile()
        service.saveUser(user)
    }
    
    func deleteUser(){
        service.deleteUser()
        name = ""
        weight = 0
        height = 0
        level = .beginner
    }
}
