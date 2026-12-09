//
//  ToDoListModal.swift
//  Track It
//
//  Created by Michael Knight on 12/8/26.
//

import SwiftUI

struct ToDoListModal: View {
    var body: some View {
        VStack {
        }
        .frame(width: 400, height: 760)
        .background(.white)
        .cornerRadius(20)
        .shadow(
            color: .black.opacity(0.9),
            radius: 100,
            x: 5,
            y: 10
        )
    }
}

#Preview {
    ToDoListModal()
}
