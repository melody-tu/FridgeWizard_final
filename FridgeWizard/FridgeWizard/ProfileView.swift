//
//  ProfileView.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/1.
//

import SwiftUI
import PhotosUI

struct ProfileView: View {
    @ObservedObject var viewModel: FridgeViewModel
    @AppStorage("username") private var username: String = "大廚"
    @State private var selectedPhoto: PhotosPickerItem? = nil
    @AppStorage("avatarData") private var avatarData: Data = Data()

    var avatarImage: UIImage? {
        UIImage(data: avatarData)
    }
    @State private var showResetAlert = false

    let bgColor = Color(red: 0.98, green: 0.96, blue: 0.93)
    let cardColor = Color(red: 1.0, green: 1.0, blue: 1.0)
    let orangeColor = Color(red: 0.95, green: 0.50, blue: 0.15)
    let greenColor = Color(red: 0.25, green: 0.72, blue: 0.45)
    let textColor = Color(red: 0.20, green: 0.12, blue: 0.05)

    var chefTitle: String {
        switch viewModel.consumedCount {
        case 0...5: return "Lv1. 廚房實習生"
        case 6...13: return "Lv2. 剩食見習巫師"
        case 14...23: return "Lv3. 冰箱元素使者"
        case 24...35: return "Lv4. 終極剩食賢者"
        default: return "Lv5. 傳奇永續大法師"
        }
    }

    var nextLevelInfo: (target: Int, label: String)? {
        switch viewModel.consumedCount {
        case 0...5: return (6, "Lv2. 剩食見習巫師")
        case 6...13: return (14, "Lv3. 冰箱元素使者")
        case 14...23: return (24, "Lv4. 終極剩食賢者")
        case 24...35: return (35, "Lv5. 傳奇永續大法師")
        default: return nil
        }
    }

    var levelProgress: Double {
        guard let info = nextLevelInfo else { return 1.0 }
        let prevTarget: Int = {
            switch viewModel.consumedCount {
            case 0...5: return 0
            case 6...13: return 6
            case 14...23: return 14
            case 24...35: return 24
            default: return 35
            }
        }()
        let range = info.target - prevTarget
        let current = viewModel.consumedCount - prevTarget
        return Double(current) / Double(range)
    }

    var body: some View {
        NavigationView {
            ZStack {
                bgColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {

                        // 頭像與暱稱
                        VStack(spacing: 12) {
                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                ZStack(alignment: .bottomTrailing) {
                                    if let avatarImage {
                                        Image(uiImage: avatarImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 100, height: 100)
                                            .clipShape(Circle())
                                            .overlay(Circle().strokeBorder(orangeColor.opacity(0.3), lineWidth: 2))
                                    } else {
                                        Image(systemName: "person.circle.fill")
                                            .font(.system(size: 80))
                                            .foregroundColor(orangeColor.opacity(0.6))
                                            .frame(width: 100, height: 100)
                                    }

                                    Image(systemName: "pencil.circle.fill")
                                        .foregroundColor(orangeColor)
                                        .font(.title2)
                                        .background(Color.white.clipShape(Circle()))
                                }
                            }
                            .onChange(of: selectedPhoto) { newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data),
                                       let compressed = image.jpegData(compressionQuality: 0.3) {
                                        avatarData = compressed
                                    }
                                }
                            }

                            TextField("請輸入暱稱", text: $username)
                                .multilineTextAlignment(.center)
                                .font(.title2.bold())
                                .foregroundColor(textColor)
                                .frame(maxWidth: 200)

                            Text(chefTitle)
                                .font(.subheadline).bold()
                                .foregroundColor(orangeColor)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(orangeColor.opacity(0.1))
                                .clipShape(Capsule())
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 升級進度條
                        VStack(alignment: .leading, spacing: 10) {
                            if let info = nextLevelInfo {
                                HStack {
                                    Text("⬆️ 距離下一職稱")
                                        .font(.subheadline).bold()
                                        .foregroundColor(textColor)
                                    Spacer()
                                    Text(info.label)
                                        .font(.caption)
                                        .foregroundColor(textColor.opacity(0.4))
                                }

                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        Capsule()
                                            .fill(Color.gray.opacity(0.15))
                                            .frame(height: 12)
                                        Capsule()
                                            .fill(LinearGradient(colors: [orangeColor, greenColor], startPoint: .leading, endPoint: .trailing))
                                            .frame(width: geometry.size.width * CGFloat(levelProgress), height: 12)
                                    }
                                }
                                .frame(height: 12)

                                HStack {
                                    Text("目前 \(viewModel.consumedCount) 個")
                                    Spacer()
                                    Text("目標 \(info.target) 個")
                                }
                                .font(.caption)
                                .foregroundColor(textColor.opacity(0.4))
                            } else {
                                Text("🏆 已達最高職稱！傳奇永續大法師")
                                    .font(.subheadline).bold()
                                    .foregroundColor(orangeColor)
                            }
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 廚房數據
                        VStack(alignment: .leading, spacing: 14) {
                            Text("📊 廚房數據統計")
                                .font(.headline)
                                .foregroundColor(textColor)

                            statRow(label: "冰箱當前食材", value: "\(viewModel.activeIngredients.count) 種")
                            Divider()
                            statRow(label: "累計已拯救食材", value: "\(viewModel.consumedCount) 個", color: greenColor)
                            Divider()
                            statRow(label: "臨期搶救次數", value: "\(viewModel.urgentConsumedCount) 次", color: .orange)
                            Divider()
                            statRow(label: "AI 魔法施法次數", value: "\(viewModel.aiRecommendationCount) 次", color: orangeColor)
                            Divider()
                            statRow(label: "收藏食譜數", value: "\(viewModel.savedRecipeCount) 道", color: .pink)
                        }
                        .padding()
                        .background(cardColor)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

                        // 重置按鈕
                        Button {
                            showResetAlert = true
                        } label: {
                            Label("重置所有資料", systemImage: "arrow.counterclockwise")
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.08))
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("👤 我的廚房")
            .alert("確定要重置嗎？", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) {}
                Button("重置", role: .destructive) {
                    viewModel.consumedCount = 0
                    viewModel.urgentConsumedCount = 0
                    viewModel.criticalConsumedCount = 0
                    viewModel.aiRecommendationCount = 0
                    viewModel.savedRecipeCount = 0
                    viewModel.stylesUsedRaw = ""
                    viewModel.savedRecipes = []
                    avatarData = Data()
                }
            } message: {
                Text("所有計數器和收藏食譜將被清空，此操作無法復原。")
            }
        }
    }

    @ViewBuilder
    func statRow(label: String, value: String, color: Color = Color(red: 0.20, green: 0.12, blue: 0.05)) -> some View {
        HStack {
            Text(label).foregroundColor(textColor)
            Spacer()
            Text(value).bold().foregroundColor(color)
        }
    }
}

#Preview {
    ProfileView(viewModel: FridgeViewModel())
}


