//
//  RecipeResultView 2.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/3.
//


import SwiftUI

struct RecipeResultView: View {
    let recipe: Recipe
    var onSave: (() -> Void)? = nil

    @State private var saved = false
    @Environment(\.dismiss) private var dismiss

    let bgColor = Color(red: 0.98, green: 0.96, blue: 0.93)
    let orangeColor = Color(red: 0.95, green: 0.50, blue: 0.15)
    let textColor = Color(red: 0.20, green: 0.12, blue: 0.05)

    var body: some View {
        NavigationStack {
            ZStack {
                bgColor.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(recipe.title)
                            .font(.title).bold()
                            .foregroundColor(textColor)

                        Text(recipe.style + " 風味")
                            .font(.subheadline).bold()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(orangeColor.opacity(0.15))
                            .foregroundColor(orangeColor)
                            .cornerRadius(8)

                        Text(recipe.description)
                            .foregroundColor(textColor.opacity(0.7))

                        Divider()

                        Text("💡 魔法烹調步驟")
                            .font(.headline)
                            .foregroundColor(textColor)

                        ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Circle()
                                    .fill(orangeColor)
                                    .frame(width: 26, height: 26)
                                    .overlay(
                                        Text("\(index + 1)")
                                            .font(.caption.bold())
                                            .foregroundColor(.white)
                                    )
                                Text(step)
                                    .foregroundColor(textColor)
                            }
                            .padding(.vertical, 4)
                        }

                        if onSave != nil {
                            Button {
                                if !saved {
                                    onSave?()
                                    saved = true
                                }
                            } label: {
                                HStack {
                                    Image(systemName: saved ? "heart.fill" : "heart")
                                    Text(saved ? "已收藏！" : "收藏這道食譜")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(saved ? Color.pink.opacity(0.15) : orangeColor.opacity(0.1))
                                .foregroundColor(saved ? .pink : orangeColor)
                                .cornerRadius(12)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("✨ 魔法食譜結果")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
