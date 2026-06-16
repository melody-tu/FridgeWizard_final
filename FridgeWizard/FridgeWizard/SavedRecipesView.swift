//
//  SavedRecipesView.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/3.
//

import SwiftUI

struct SavedRecipesView: View {
    @ObservedObject var viewModel: FridgeViewModel

    let bgColor = Color(red: 0.98, green: 0.96, blue: 0.93)
    let cardColor = Color(red: 1.0, green: 1.0, blue: 1.0)
    let orangeColor = Color(red: 0.95, green: 0.50, blue: 0.15)
    let textColor = Color(red: 0.20, green: 0.12, blue: 0.05)

    var body: some View {
        NavigationStack {
            ZStack {
                bgColor.ignoresSafeArea()

                if viewModel.savedRecipes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundColor(orangeColor.opacity(0.4))
                        Text("還沒有收藏的食譜")
                            .font(.headline)
                            .foregroundColor(textColor)
                        Text("施展魔法後點擊收藏，食譜就會出現在這裡！")
                            .font(.caption)
                            .foregroundColor(textColor.opacity(0.4))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    List {
                        ForEach(viewModel.savedRecipes, id: \.title) { recipe in
                            NavigationLink {
                                RecipeResultView(recipe: recipe)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(recipe.title)
                                        .font(.headline)
                                        .foregroundColor(textColor)
                                    Text(recipe.style + " 風味")
                                        .font(.caption)
                                        .foregroundColor(orangeColor)
                                    Text(recipe.description)
                                        .font(.caption)
                                        .foregroundColor(textColor.opacity(0.5))
                                        .lineLimit(2)
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(cardColor)
                        }
                        .onDelete { indexSet in
                            viewModel.savedRecipes.remove(atOffsets: indexSet)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(bgColor)
                }
            }
            .navigationTitle("❤️ 收藏食譜")
            .toolbar {
                if !viewModel.savedRecipes.isEmpty {
                    EditButton()
                        .foregroundColor(orangeColor)
                }
            }
        }
    }
}

#Preview {
    SavedRecipesView(viewModel: FridgeViewModel())
}
