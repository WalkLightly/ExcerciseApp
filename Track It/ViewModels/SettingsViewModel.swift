import Foundation
import Observation
internal import Combine

class SettingsViewModel : ObservableObject {
    @Published var todoListItems: [TodoListItem] = []
    
    func getTodoListItems() async throws -> [TodoListItem] {
        var todoList: [TodoListItem] = []
        
        do {
            todoList = try await SettingsAPI.shared.getTodoListItems()
        }
        
        return todoList
    }
    
    func addTodoListItem(text: String) async throws -> Void {
        do {
            try await SettingsAPI.shared.addTodoListItem(text: text)
        }
    }
    
    func removeTodoListItem(id: String) async throws -> Void {
        do {
            try await SettingsAPI.shared.removeTodoListItem(id: id)
        }
    }
}
