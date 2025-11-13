//
//  TodayView.swift
//  WriteOn
//
//  Created by Tanushree Arora on 11/13/25.
//

import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Quote.generatedDate, order: .reverse) private var quotes: [Quote]
    @Query private var entries: [JournalEntry]
//    @Query private var settings: [AppSettings]
    
    @State private var isGenerating = false
    @State private var errorMessage: String?
    
//    var isPremium: Bool {
//        settings.first?.isPremium ?? false
//    }
    
    var body: some View {
        NavigationStack {
            ZStack{
                LinearGradient(
                    colors: [
                        Color.purple.opacity(0.3),
                        Color.blue.opacity(0.2),
                        Color.white
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack (spacing: 30){
                        // Date Header
                        VStack(spacing: 8){
                            Text(Date().formatted(date: .complete, time: .omitted))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("Your Daily Reflection")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .padding(.top, 40)
                        
                        //Quote Card
                        if let quote = todayQuote{
                            QuoteCard(quote:quote.text)
                        } else {
                            EmptyQuoteCard(
                            isGenerating: isGenerating,
//                            isPremium: isPremium,
                            hasEntries: !entries.isEmpty,
                            errorMessage: errorMessage
                            ){
                                generateQuote()
                            }
                        }
                        
                        //QuoteStats
                        if !entries.isEmpty{
                            StatsCard(entryCount: entries.count, quoteCount: quotes.count)
                        }
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("WriteOn")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func generateQuote(){
        guard !entries.isEmpty else {
            errorMessage = "Write some journal entries first!"
            return
        }
        
        isGenerating = true
        errorMessage = nil
        
        Task {
            do {
                let service = QuoteGenerationService()
                let quoteText: String
                
                if isPremium {
                    quoteText = try await service.generateQuote(from: entries)
                } else {
                    try? await Task.sleep(for: .seconds(1))
                    quoteText = service.getGenericQuote()
                }
                
                let newQuote = Quote(
                    text: quoteText,
                    generatedDate: Date(),
                    basedonEntryDates: entries.prefix(7).map { $0.date}
                )
                modelContext.insert(newQuote)
                try modelContext.save()
                
                isGenerating = false
            } catch {
                isGenerating = false
                errorMessage = "Failed to generate a quote. Please try again"
                print("Error: \(error)")
            }
        }
    }
}

struct QuoteCard: View {
    let quote: String
    
    var body: some View {
        VStack(spacing: 20){
            Image(systemName: "quote.opening")
                .font(.system(size:30))
                .foregroundStyle(.purple.opacity(0.6))
            
            Text(quote)
                .font(.title2)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .lineSpacing(8)
                .foregroundStyle(.primary)
            
            Image(systemName: "quote.closing")
                .font(.system(size: 30))
                .foregroundStyle(.purple.opacity(0.6))
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 20, x:0, y:10)
        )
        .padding(.horizontal, 10)
    }
}

struct StatsCard: View {
    let entryCount: Int
    let quoteCount: Int
    
    var body: some View {
        HStack(spacing: 30){
            StatItem(icon: "book.fill", value: entryCount, label: "Entries")
            Divider()
                .frame(height: 40)
            StatItem(icon: "quote.bubble.fill", value: quoteCount, label: "Quotes")
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16)
            .fill(.white.opacity(0.7)))
    }
}

struct StatItem: View {
    let icon: String
    let value: Int
    let label: String
    
    var body: some View {
        VStack(spacing: 8){
          Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.purple)
            
            Text("\(value)")
                .font(.title)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    TodayView()
}
