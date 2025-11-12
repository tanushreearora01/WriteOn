//
//  ContentView.swift
//  WriteOn
//
//  Created by Tanushree Arora on 11/13/25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    var body: some View {
        TabView(selection: $selectedTab){
            TodayView()
                .tabItem{
                    Label("Today", systemImage: "quote.bubble.fill")
                }.tag(0)
            
            JournalListView()
                .tabItem{
                    Label("Journal", systemImage: "book.fill")
                }.tag(1)
            
            SettingsView()
                .tabItem{
                    Label("Settings", systemImage: "gearshape.fill")
                }.tag(2)
        }
        .tint(.purple)
    }
       
    
}

#Preview {
    ContentView()
}
