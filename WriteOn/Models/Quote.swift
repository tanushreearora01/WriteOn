//
//  Quote.swift
//  WriteOn
//
//  Created by Tanushree Arora on 11/13/25.
//

import Foundation
import SwiftData

@Model
class Quote{
    @Attribute(.unique) var id: UUID
    var text: String
    var generatedDate: Date
    var basedonEntryDates: [Date]
    
    init(text: String, generatedDate: Date = Date(), basedonEntryDates: [Date] = []){
        self.id = UUID()
        self.text = text
        self.generatedDate = generatedDate
        self.basedonEntryDates = basedonEntryDates
    }
}
