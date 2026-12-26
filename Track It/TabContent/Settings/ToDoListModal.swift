//
//  ToDoListModal.swift
//  Track It
//
//  Created by Michael Knight on 12/8/26.
//

import SwiftUI

struct ToDoListModal: View {
    @StateObject private var viewModel = SettingsViewModel()
    @FocusState var showTextField: Bool
    @State private var todoListItems: [TodoListItem] = []
    
    @State private var newTodoListItem: String = ""
    
    func deleteTodo(index: IndexSet) -> Void {
        //print(todoListItems[index])
        if let firstIndex = index.first {
            Task {
                try await viewModel.removeTodoListItem(id: todoListItems[firstIndex].id)
            }
        }
    }
    
    var body: some View {
        VStack {
            List {
                if !todoListItems.isEmpty {
                    ForEach($todoListItems) { $todo in
                        // Your custom row view
                        HStack {
                            Text(todo.text)
                                .font(
                                    .custom("Inder-Regular", size: 18)
                                )
                                .foregroundStyle(.darkBlue)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparatorTint(.gray.opacity(0.2))
                        .padding(.vertical, 12)
                        .padding(.horizontal, 15)
                    }
                    .onDelete { offsets in
                        deleteTodo(index: offsets)
                    }
                }
            }
            .listStyle(.plain)
            .frame(height: 470)
            .scrollContentBackground(.hidden)
           
            TextField("", text: $newTodoListItem, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3, reservesSpace: true)
                        .padding(12)
                        .background(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                        )
                        .padding()
                        .font(
                            .custom("Inder-Regular", size: 15)
                        ).foregroundStyle(.darkBlue)
                        .focused($showTextField)

            HStack {
                Spacer()
                Button {
                    Task {
                        try await viewModel.addTodoListItem(text: newTodoListItem)
                        
                        newTodoListItem = ""
                        // refetch
                        todoListItems = try await viewModel.getTodoListItems()
                        showTextField = false
                    }
                } label: {
                    Text("Add")
                        .font(.custom("Inder-Regular", size: 23))
                        .foregroundStyle(.primaryBlue)
                        .padding(.trailing, 20)
                }
                .padding(0)
            } .padding(.bottom, showTextField ? 400 : 0)
        }
        .frame(width: 400, height: 660)
        .background(.white)
        .cornerRadius(20)
        .shadow(
            color: .black.opacity(0.9),
            radius: 100,
            x: 5,
            y: 10
        )
        .onAppear {
            showTextField = false;
            Task {
               todoListItems = try await viewModel.getTodoListItems()
            }
        }
    }
}

#Preview {
    ToDoListModal()
}
