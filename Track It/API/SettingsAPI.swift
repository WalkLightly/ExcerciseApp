import FirebaseFirestore
import Foundation

class SettingsAPI {
    static let shared = SettingsAPI()
    var db = Firestore.firestore()
    
    private init() {
        
    }
    
    func getTodoListItems() async throws -> [TodoListItem] {
        var todoList: [TodoListItem] = []
        do {
            let querySnapshot = try await db.collection("enhancements")
                .getDocuments()
            
            for document in querySnapshot.documents {
                let data = document.data()
                
                let todoListItem = TodoListItem(
                    text: data["text"] as? String ?? "",
                    id: document.documentID
                )
                
                todoList.append(todoListItem)

            }
        } catch {
            print("Error getting todolist items: \(error)")
        }
        return todoList
    }
    
    func addTodoListItem(text: String) async throws -> Void {
        let newDocRef = db.collection("enhancements").document()
        try await newDocRef.setData([
            "text": text
        ])
        print(
            "Successfully created a new document with an empty array."
        )
    }
    
    func removeTodoListItem(id: String) async throws -> Void {
        try await db.collection("enhancements").document(id).delete()
    }
}
