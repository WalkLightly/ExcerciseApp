//
//  MuscleGroupsAPI.swift
//  Track It
//
//  Created by Michael Knight on 6/13/26.
//
import Foundation
import FirebaseFirestore

class MuscleGroupsAPI {
    static let shared = MuscleGroupsAPI()
    var db = Firestore.firestore()

    private init() {

    }

    func getAllMuscleGroups() async throws -> [MuscleGroup] {
        var muscleGroups: [MuscleGroup] = []
        
        do {
            let querySnapshot = try await db.collection("muscle_groups")
                .getDocuments()
            
            for document in querySnapshot.documents {
                let data = document.data()
                
                let muscleGroup = MuscleGroup(
                    id: document.documentID,
                    name: data["name"] as? String ?? "",
                    standardWorkout: data["standardWorkout"] as? [String] ?? [""]
                )

                muscleGroups.append(muscleGroup)
            }
        } catch {
            print("Error getting muscle groups: \(error)")
        }

        return muscleGroups
    }
    
    func removeExerciseFromStandardWorkout(exercise: String, muscleGroup: String) async throws -> Void {
      
        do {
            let snapshot = try await db.collection("muscle_groups")
                .whereField("name", isEqualTo: muscleGroup)
                .limit(to: 1)
                .getDocuments()
            
            guard let document = snapshot.documents.first else {
                print("No document found with name '\(muscleGroup)'.")
                return
            }
            
            try await document.reference.updateData([
                "standardWorkout": FieldValue.arrayRemove([exercise])
            ])
        } catch {
            print("Error getting muscle groups: \(error)")
        }
    }
    
    func addExerciseFromStandardWorkout(exercise: String, muscleGroup: String) async throws -> Void {
        print(exercise)
        print(muscleGroup)
        do {
            let snapshot = try await db.collection("muscle_groups")
                    .whereField("name", isEqualTo: muscleGroup)
                    .limit(to: 1)
                    .getDocuments()

                guard let document = snapshot.documents.first else {
                    print("No document found with name '\(muscleGroup)'.")
                    return
                }

                try await document.reference.updateData([
                    "standardWorkout": FieldValue.arrayUnion([exercise])
                ])
            
        } catch {
            print("Error getting muscle groups: \(error)")
        }
    }

}
