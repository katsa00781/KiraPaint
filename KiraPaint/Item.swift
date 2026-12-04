//
//  Item.swift
//  KiraPaint
//
//  Created by Kácsor Zsolt on 2026. 12. 04..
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
