//
//  ContentView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import SwiftUI

enum Tab {
    case home, map, settings
}

struct ContentView: View {
    @State private var selectedTab: Tab = .home
    
    var body: some View {
        TabView(selection: $selectedTab) {
            TaskListView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(Tab.home)
            
            SettingsTabView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(Tab.settings)
            
            CreateTaskView()
                .tabItem { Label("Add Task", systemImage: "plus") }
                .tag(Tab.map)
        }
        .accentColor(.purple)
        .toolbarBackground(Color.black, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .onAppear {
            // iOS 15+ way to customize tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.black
            
            // Apply the appearance to all tab bars
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    ContentView()
}
