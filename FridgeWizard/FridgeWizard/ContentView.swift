//
//  ContentView.swift
//  FridgeWizard
//
//  Created by 114-2Workshop16 on 2026/6/1.
//
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = FridgeViewModel()

    var body: some View {
        TabView {
            MagicView(viewModel: viewModel)
                .tabItem {
                    Label("剩食魔法", systemImage: "wand.and.stars")
                }

            ChallengeView(viewModel: viewModel)
                .tabItem {
                    Label("剩食終結者", systemImage: "trophy.fill")
                }

            SavedRecipesView(viewModel: viewModel)
                .tabItem {
                    Label("收藏食譜", systemImage: "heart.fill")
                }

            ProfileView(viewModel: viewModel)
                .tabItem {
                    Label("我的廚房", systemImage: "house.fill")
                }
        }
        .accentColor(Color(red: 0.95, green: 0.50, blue: 0.15))
        .preferredColorScheme(.light)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1)

            let itemAppearance = UITabBarItemAppearance()
            itemAppearance.normal.iconColor = UIColor(red: 0.20, green: 0.12, blue: 0.05, alpha: 0.3)
            itemAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(red: 0.20, green: 0.12, blue: 0.05, alpha: 0.3)]
            itemAppearance.selected.iconColor = UIColor(red: 0.95, green: 0.50, blue: 0.15, alpha: 1)
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(red: 0.95, green: 0.50, blue: 0.15, alpha: 1)]

            appearance.stackedLayoutAppearance = itemAppearance
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    ContentView()
}
