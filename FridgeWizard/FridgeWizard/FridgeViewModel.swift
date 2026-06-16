//
//  FridgeViewModel.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/1.
//

import Foundation
import SwiftUI
import Combine

class FridgeViewModel: ObservableObject {

    @Published var ingredients: [Ingredient] = [
        Ingredient(name: "豬肉", expireDate: Date().addingTimeInterval(86400 * 0)),
        Ingredient(name: "雞蛋", expireDate: Date().addingTimeInterval(86400 * 1)),
        Ingredient(name: "番茄", expireDate: Date().addingTimeInterval(86400 * 2)),
        Ingredient(name: "起司", expireDate: Date().addingTimeInterval(86400 * 3)),
        Ingredient(name: "洋蔥", expireDate: Date().addingTimeInterval(86400 * 5))
    ]

    @Published var savedRecipes: [Recipe] = [] {
        didSet {
            if let encoded = try? JSONEncoder().encode(savedRecipes) {
                UserDefaults.standard.set(encoded, forKey: "savedRecipes")
            }
        }
    }

    @AppStorage("consumedCount") var consumedCount: Int = 0
    @AppStorage("urgentConsumedCount") var urgentConsumedCount: Int = 0
    @AppStorage("criticalConsumedCount") var criticalConsumedCount: Int = 0
    @AppStorage("aiRecommendationCount") var aiRecommendationCount: Int = 0
    @AppStorage("savedRecipeCount") var savedRecipeCount: Int = 0
    @AppStorage("stylesUsedRaw") var stylesUsedRaw: String = ""

    let weeklyTarget: Double = 10

    var stylesUsed: Set<String> {
        Set(stylesUsedRaw.components(separatedBy: ",").filter { !$0.isEmpty })
    }

    var activeIngredients: [Ingredient] {
        ingredients
            .filter { !$0.isConsumed }
            .sorted { $0.expireDate < $1.expireDate }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "savedRecipes"),
           let decoded = try? JSONDecoder().decode([Recipe].self, from: data) {
            self.savedRecipes = decoded
        }
    }

    func addIngredient(name: String, expireDate: Date) {
        let newItem = Ingredient(name: name, expireDate: expireDate)
        ingredients.append(newItem)
    }

    func consumeIngredient(id: UUID) {
        guard let index = ingredients.firstIndex(where: { $0.id == id }) else { return }
        let target = ingredients[index]
        ingredients[index].isConsumed = true
        consumedCount += 1

        let calendar = Calendar.current
        let daysLeft = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: Date()),
            to: calendar.startOfDay(for: target.expireDate)
        ).day ?? 99

        if daysLeft <= 1 { criticalConsumedCount += 1 }
        if daysLeft <= 3 { urgentConsumedCount += 1 }
    }

    func saveRecipe(_ recipe: Recipe) {
        guard !savedRecipes.contains(where: { $0.title == recipe.title }) else { return }
        savedRecipes.append(recipe)
        savedRecipeCount += 1
    }

    func generateAIShortcut(style: String, completion: @escaping (Recipe) -> Void) {
        aiRecommendationCount += 1
        let availableItems = activeIngredients.map { $0.name }

        if availableItems.isEmpty {
            completion(Recipe(
                title: "🍳 冰箱空空如也",
                style: style,
                description: "沒材料就無法施展魔法喔！",
                steps: ["請先新增一些食材吧！"]
            ))
            return
        }

        Task {
            do {
                let aiService = try AIRecipeService()
                let recipe = try await aiService.generateRecipe(style: style, ingredients: availableItems)
                DispatchQueue.main.async {
                    var styles = self.stylesUsed
                    styles.insert(style)
                    self.stylesUsedRaw = styles.joined(separator: ",")
                    completion(recipe)
                }
            } catch {
                print("API 呼叫失敗，切換至備援: \(error)")
                let mainItem = availableItems.first ?? "剩食"
                let fallbackRecipe = Recipe(
                    title: "💡 \(style)風特製\(mainItem)",
                    style: style,
                    description: "已自動啟動備援配對引擎，優先拯救臨期食材 [\(mainItem)]。",
                    steps: [
                        "將冰箱現有的食材優先洗淨切塊處理。",
                        "熱鍋下油，將臨期食材倒入並以 \(style) 風味調料大火快炒。",
                        "確認熟成度與鹹淡口感後即可起鍋。"
                    ]
                )
                DispatchQueue.main.async {
                    completion(fallbackRecipe)
                }
            }
        }
    }
}
