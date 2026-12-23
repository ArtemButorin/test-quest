//
//  Item.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
