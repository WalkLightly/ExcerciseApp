//
//  TodoListItem.swift
//  Track It
//
//  Created by Michael Knight on 12/25/26.
//

import Foundation
import FirebaseFirestore

struct TodoListItem: Codable, Identifiable {
    var text: String
    var id: String
}
