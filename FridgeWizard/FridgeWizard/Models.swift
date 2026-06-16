//
//  Model.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/1.
//

import Foundation

struct Ingredient: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var expireDate: Date
    var isConsumed: Bool = false
}

struct Recipe: Identifiable, Codable {
    var id: UUID = UUID()
    let title: String
    let style: String
    let description: String
    let steps: [String]
}
