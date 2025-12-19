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
    @Published private(set) var hasUser: Bool = false
    
    private let service: UserService
    
    init(service: UserService = .service) {
        self.service = service
        load()
    }
    
    
    func load(){
        if let user = service.loadUser() {
            name = user.name
            weight = user.weight
            height = user.height
            level = user.level
            hasUser = true
        } else {
            hasUser = false
            print("Error loading from Storage")
        }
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
        hasUser = true
    }
    
    func deleteUser(){
        service.deleteUser()
        name = ""
        weight = 0
        height = 0
        level = .beginner
        hasUser = false
    }
}
