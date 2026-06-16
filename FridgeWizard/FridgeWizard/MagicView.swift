//
//  Untitled.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/1.
//
import SwiftUI

struct MagicView: View {
    @ObservedObject var viewModel: FridgeViewModel
    @State private var ingredientName = ""
    @State private var expireDate = Date()
    @State private var selectedStyle = "台式"
    @State private var rotation = 0.0
    @State private var showRecipeSheet = false
    @State private var generatedRecipe: Recipe?
    @State private var isCasting = false

    let styles = ["台式", "日式", "韓式", "義式", "川菜", "泰式", "美式", "中式", "法式", "印度", "🎲 驚喜"]
    let allRandomStyles = ["地中海", "越南", "墨西哥", "西班牙", "港式", "土耳其", "摩洛哥", "希臘", "泰北", "秘魯", "夏威夷", "北歐"]

    let bgColor = Color(red: 0.98, green: 0.96, blue: 0.93)
    let cardColor = Color(red: 1.0, green: 1.0, blue: 1.0)
    let orangeColor = Color(red: 0.95, green: 0.50, blue: 0.15)
    let greenColor = Color(red: 0.25, green: 0.72, blue: 0.45)
    let textColor = Color(red: 0.20, green: 0.12, blue: 0.05)

    var body: some View {
        NavigationStack {
            ZStack {
                bgColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {

                        // 標題
                        VStack(spacing: 4) {
                            Text("🔮 冰箱魔法師")
                                .font(.largeTitle).bold()
                                .foregroundColor(.black)
                            Text("利用現有食材施展剩食魔法")
                                .foregroundColor(textColor.opacity(0.5))
                                .font(.subheadline)
                        }

                        // 新增食材
                        VStack(spacing: 12) {
                            TextField("輸入食材", text: $ingredientName)
                                .textFieldStyle(.roundedBorder)

                            DatePicker("到期日", selection: $expireDate, displayedComponents: .date)
                                .foregroundColor(textColor)

                            Button {
                                guard !ingredientName.isEmpty else { return }
                                viewModel.addIngredient(name: ingredientName, expireDate: expireDate)
                                ingredientName = ""
                            } label: {
                                Label("加入冰箱", systemImage: "plus.circle.fill")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .foregroundColor(.white)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(orangeColor)
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 食材清單
                        VStack(alignment: .leading, spacing: 10) {
                            Text("🧊 我的冰箱")
                                .font(.headline)
                                .foregroundColor(textColor)

                            ForEach(viewModel.activeIngredients, id: \.id) { ingredient in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(ingredient.name)
                                            .foregroundColor(textColor)
                                        Text(ingredient.expireDate, style: .date)
                                            .font(.caption)
                                            .foregroundColor(textColor.opacity(0.4))
                                    }
                                    Spacer()

                                    let daysLeft = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: ingredient.expireDate)).day ?? 99
                                    if daysLeft <= 0 {
                                        Text("今天到期！").font(.caption).foregroundColor(.red).bold()
                                    } else if daysLeft <= 3 {
                                        Text("\(daysLeft)天後到期").font(.caption).foregroundColor(.orange)
                                    }

                                    Button("消耗") {
                                        viewModel.consumeIngredient(id: ingredient.id)
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(greenColor)
                                }
                                .padding(.vertical, 6)
                                .padding(.horizontal, 10)
                                .background(urgencyColor(for: ingredient))
                                .cornerRadius(10)
                            }
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 風格選擇
                        VStack(alignment: .leading, spacing: 12) {
                            Text("🍳 選擇料理風格")
                                .font(.headline)
                                .foregroundColor(textColor)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(styles, id: \.self) { style in
                                        Button {
                                            selectedStyle = style
                                        } label: {
                                            Text(style)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(selectedStyle == style ? orangeColor : bgColor)
                                                .foregroundColor(selectedStyle == style ? .white : textColor)
                                                .clipShape(Capsule())
                                                .overlay(
                                                    Capsule().strokeBorder(orangeColor.opacity(0.3), lineWidth: 1)
                                                )
                                        }
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 魔法轉盤
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(orangeColor.opacity(0.1))
                                    .frame(width: 180, height: 180)
                                Circle()
                                    .strokeBorder(orangeColor.opacity(0.3), lineWidth: 2)
                                    .frame(width: 180, height: 180)
                                Image(systemName: "fork.knife")
                                    .font(.system(size: 60))
                                    .foregroundColor(orangeColor)
                                    .rotationEffect(.degrees(rotation))
                            }

                            if isCasting {
                                ProgressView("施法中請稍後…")
                                    .tint(orangeColor)
                            }

                            Button {
                                guard !isCasting else { return }
                                isCasting = true
                                withAnimation(.spring(response: 1.2, dampingFraction: 0.7)) {
                                    rotation += 1080
                                }
                                let style: String
                                if selectedStyle == "🎲 驚喜" {
                                    style = allRandomStyles.randomElement() ?? "地中海"
                                } else {
                                    style = selectedStyle
                                }
                                viewModel.generateAIShortcut(style: style) { recipe in
                                    self.generatedRecipe = recipe
                                    self.showRecipeSheet = true
                                    self.isCasting = false
                                }
                            } label: {
                                Label(isCasting ? "施法中…" : "✨ 開始施法 ✨", systemImage: "wand.and.stars")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(orangeColor)
                                    .foregroundColor(.white)
                                    .cornerRadius(14)
                                    .font(.headline)
                            }
                            .disabled(isCasting)
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .padding()
                }
            }
            .navigationTitle("FridgeWizard")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showRecipeSheet) {
            if let recipe = generatedRecipe {
                RecipeResultView(recipe: recipe, onSave: {
                    viewModel.saveRecipe(recipe)
                })
            }
        }
    }

    func urgencyColor(for ingredient: Ingredient) -> Color {
        let daysLeft = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: ingredient.expireDate)).day ?? 99
        if daysLeft <= 0 { return Color.red.opacity(0.1) }
        if daysLeft <= 3 { return Color.orange.opacity(0.08) }
        return bgColor
    }
}

#Preview {
    MagicView(viewModel: FridgeViewModel())
}
