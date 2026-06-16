//
//  ChallengeView.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/1.
//

import SwiftUI

struct Badge: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let detail: String
    let isUnlocked: Bool
    let tier: String
}

struct ChallengeView: View {
    @ObservedObject var viewModel: FridgeViewModel

    let bgColor = Color(red: 0.98, green: 0.96, blue: 0.93)
    let cardColor = Color(red: 1.0, green: 1.0, blue: 1.0)
    let orangeColor = Color(red: 0.95, green: 0.50, blue: 0.15)
    let greenColor = Color(red: 0.25, green: 0.72, blue: 0.45)
    let textColor = Color(red: 0.20, green: 0.12, blue: 0.05)

    var badges: [Badge] {
        [
            Badge(imageName: "badge_seed", title: "剩食新芽", detail: "第一次消耗食材", isUnlocked: viewModel.consumedCount >= 1, tier: "銅"),
            Badge(imageName: "badge_wizard", title: "初級魔法師", detail: "消耗 3 個食材", isUnlocked: viewModel.consumedCount >= 3, tier: "銅"),
            Badge(imageName: "badge_magic", title: "召喚術士", detail: "第一次使用 AI", isUnlocked: viewModel.aiRecommendationCount >= 1, tier: "銅"),
            Badge(imageName: "badge_heart", title: "食譜收藏家", detail: "收藏第一道食譜", isUnlocked: viewModel.savedRecipeCount >= 1, tier: "銅"),
            Badge(imageName: "badge_fridge", title: "冰箱探索者", detail: "新增 5 個食材", isUnlocked: viewModel.ingredients.count >= 5, tier: "銅"),
            Badge(imageName: "badge_plate", title: "清盤達人", detail: "消耗 5 個食材", isUnlocked: viewModel.consumedCount >= 5, tier: "銅"),

            Badge(imageName: "badge_clock", title: "時間管理大師", detail: "搶救 3 個黃色食材", isUnlocked: viewModel.urgentConsumedCount >= 3, tier: "銀"),
            Badge(imageName: "badge_explorer", title: "料理探險家", detail: "嘗試 5 種料理風格", isUnlocked: viewModel.stylesUsed.count >= 5, tier: "銀"),
            Badge(imageName: "badge_book", title: "食譜圖書館", detail: "收藏 5 道食譜", isUnlocked: viewModel.savedRecipeCount >= 5, tier: "銀"),
            Badge(imageName: "badge_robot", title: "AI 重度用戶", detail: "施法 10 次", isUnlocked: viewModel.aiRecommendationCount >= 10, tier: "銀"),
            Badge(imageName: "badge_veggie", title: "蔬食鬥士", detail: "消耗 10 個食材", isUnlocked: viewModel.consumedCount >= 10, tier: "銀"),
            Badge(imageName: "badge_recycle", title: "零廢棄挑戰者", detail: "搶救 5 個黃色食材", isUnlocked: viewModel.urgentConsumedCount >= 5, tier: "銀"),

            Badge(imageName: "badge_fire", title: "臨期大審判官", detail: "消滅 5 個紅色食材", isUnlocked: viewModel.criticalConsumedCount >= 5, tier: "金"),
            Badge(imageName: "badge_chef", title: "剩食料理大師", detail: "消耗 20 個食材", isUnlocked: viewModel.consumedCount >= 20, tier: "金"),
            Badge(imageName: "badge_globe", title: "環球風味王", detail: "嘗試 10 種料理風格", isUnlocked: viewModel.stylesUsed.count >= 10, tier: "金"),
            Badge(imageName: "badge_diamond", title: "食譜典藏家", detail: "收藏 15 道食譜", isUnlocked: viewModel.savedRecipeCount >= 15, tier: "金"),
            Badge(imageName: "badge_trophy", title: "剩食終結傳說", detail: "消耗 50 個食材", isUnlocked: viewModel.consumedCount >= 50, tier: "金"),
            Badge(imageName: "badge_star", title: "魔法大師", detail: "施法 30 次", isUnlocked: viewModel.aiRecommendationCount >= 30, tier: "金"),
        ]
    }

    var unlockedCount: Int { badges.filter { $0.isUnlocked }.count }

    var body: some View {
        NavigationView {
            ZStack {
                bgColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {

                        // 統計卡片
                        HStack(spacing: 12) {
                            StatCard(value: "\(viewModel.consumedCount)", label: "總消耗", color: greenColor, icon: "🟢", cardColor: cardColor, textColor: textColor)
                            StatCard(value: "\(viewModel.urgentConsumedCount)", label: "臨期搶救", color: .orange, icon: "🟠", cardColor: cardColor, textColor: textColor)
                            StatCard(value: "\(viewModel.aiRecommendationCount)", label: "AI 施法", color: orangeColor, icon: "🤖", cardColor: cardColor, textColor: textColor)
                        }

                        // 進度條
                        VStack(alignment: .leading, spacing: 12) {
                            Label("📊 本週剩食消滅進度", systemImage: "chart.bar.fill")
                                .font(.headline)
                                .foregroundColor(textColor)

                            let progress = min(Double(viewModel.consumedCount) / viewModel.weeklyTarget, 1.0)

                            VStack(spacing: 6) {
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.gray.opacity(0.15)).frame(height: 14)
                                        Capsule()
                                            .fill(LinearGradient(colors: [orangeColor, greenColor], startPoint: .leading, endPoint: .trailing))
                                            .frame(width: geometry.size.width * CGFloat(progress), height: 14)
                                    }
                                }
                                .frame(height: 14)

                                HStack {
                                    Text("已拯救 \(viewModel.consumedCount) 個")
                                    Spacer()
                                    Text("目標 \(Int(viewModel.weeklyTarget)) 個")
                                }
                                .font(.caption)
                                .foregroundColor(textColor.opacity(0.5))
                            }
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 勳章牆
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Label("🏅 成就勳章", systemImage: "medal.fill")
                                    .font(.headline)
                                    .foregroundColor(textColor)
                                Spacer()
                                Text("\(unlockedCount) / \(badges.count) 已解鎖")
                                    .font(.caption)
                                    .foregroundColor(textColor.opacity(0.4))
                            }

                            tierSection(title: "🥉 銅牌成就", tier: "銅", color: Color(red: 0.72, green: 0.45, blue: 0.20))
                            tierSection(title: "🥈 銀牌成就", tier: "銀", color: Color(red: 0.60, green: 0.60, blue: 0.65))
                            tierSection(title: "🥇 金牌成就", tier: "金", color: Color(red: 0.85, green: 0.65, blue: 0.10))
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(15)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .padding()
                }
            }
            .navigationTitle("🏆 剩食終結者")
        }
    }

    @ViewBuilder
    func tierSection(title: String, tier: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline).bold()
                .foregroundColor(textColor.opacity(0.5))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(badges.filter { $0.tier == tier }) { badge in
                    BadgeView(badge: badge, tierColor: color, textColor: textColor)
                }
            }
        }
    }
}

struct BadgeView: View {
    let badge: Badge
    let tierColor: Color
    let textColor: Color
    @State private var showDetail = false

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(badge.isUnlocked ? tierColor.opacity(0.15) : Color.gray.opacity(0.08))
                    .frame(width: 80, height: 80)
                if badge.isUnlocked {
                    Circle()
                        .strokeBorder(tierColor, lineWidth: 2.5)
                        .frame(width: 80, height: 80)
                }
                Image(badge.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 50)
                    .grayscale(badge.isUnlocked ? 0 : 1)
                    .opacity(badge.isUnlocked ? 1 : 0.3)
            }
            .scaleEffect(badge.isUnlocked ? 1.0 : 0.88)
            .animation(.spring(), value: badge.isUnlocked)
            .onTapGesture { showDetail = true }

            Text(badge.title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(badge.isUnlocked ? textColor : textColor.opacity(0.3))
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(badge.detail)
                .font(.system(size: 9))
                .foregroundColor(textColor.opacity(0.35))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .alert(badge.isUnlocked ? "🎉 \(badge.title)" : "🔒 \(badge.title)", isPresented: $showDetail) {
            Button("好的", role: .cancel) {}
        } message: {
            Text(badge.isUnlocked ? "已解鎖！\n\(badge.detail)" : "尚未解鎖\n條件：\(badge.detail)")
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let color: Color
    let icon: String
    let cardColor: Color
    let textColor: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(icon).font(.title2)
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(textColor.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(cardColor)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    ChallengeView(viewModel: FridgeViewModel())
}

