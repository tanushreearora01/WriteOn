//
//  JournalEntry.swift
//  WriteOn
//
//  Created by Tanushree Arora on 11/13/25.
//

import SwiftData
import Foundation

@Model
class JournalEntry {
    @Attribute(.unique) var id: UUID
    var content: String
    var date: Date
    var mood: String?
    
    init(content: String, date: Date = Date(), mood: String? = nil){
        self.id = UUID()
        self.content = content
        self.date = date
        self.mood = mood
    }
}
