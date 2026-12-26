//
//  ExcercisesAPI.swift
//  Track It
//
//  Created by Michael Knight on 6/13/26.
//
import FirebaseFirestore
import Foundation

class ExcercisesAPI {
    static let shared = ExcercisesAPI()
    var db = Firestore.firestore()

    private init() {

    }

    func getAllExcercises() async throws -> [Excercise] {
        var excercises: [Excercise] = []

        do {
            let snapshot = try await db.collection("exercises").getDocuments()

            for document in snapshot.documents {
                do {
                    let exercise = try document.data(as: Excercise.self, decoder: Firestore.Decoder())
                    excercises.append(exercise)

                } catch {
                    print("Error decoding a specific document: \(error)")
                }
            }
        } catch {
            print("Error fetching collection: \(error.localizedDescription)")
        }
        
        
        return excercises
    }
    
    func updateStartingWeight(exerciseName: String, newWeight: String) async throws -> Void {
        print(exerciseName)
        print(newWeight)
        do {
            let snapshot = try await db.collection("exercises")
                .whereField("name", isEqualTo: exerciseName)
                .getDocuments()
            
            guard let document = snapshot.documents.first else {
                print("No document found with name: \(exerciseName)")
                return
            }
            
            // 3. Update the field
            try await document.reference.updateData([
                "startingWeight": newWeight,
                "startingWeightDate": Date()
            ])
        } catch {
            print("Error updating document")
        }
    }
    
    func deleteWorkoutFromExerciseList(exerciseName: String, date: String) {
        // this will be called once it's deleted yo
    }
    
    func addExcercise(name: String, location: String, muscleGroup: String) async throws -> Void {
        let newDocRef = db.collection("exercises").document()
        try await newDocRef.setData([
            "name": name,
            "location": location,
            "muscleGroup": muscleGroup,
            "startingWeight": "",
            "startingWeightDate": Date()
        ])
        print(
            "Successfully created a new document with an empty array."
        )
    }
    
    func removeExcerciseFromWorkout(id: String, name: String) async throws -> Void {
        let docRef = db.collection("muscle_group_workouts").document(id)
        
            let normalizedTarget = name
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()

        _ = try await db.runTransaction { transaction, errorPointer in
            let snapshot: DocumentSnapshot
            do {
                snapshot = try transaction.getDocument(docRef)
            } catch let error as NSError {
                errorPointer?.pointee = error
                return nil
            }
            
            guard let data = snapshot.data(),
                  let exercises = data["exercises"] as? [[String: Any]] else {
                return nil
            }
            
            let updatedExercises = exercises.filter { exercise in
                guard let name = exercise["name"] as? String else { return true }
                return name
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased() != normalizedTarget
            }
            
            transaction.updateData(["exercises": updatedExercises], forDocument: docRef)
            
            return nil
        }
    }
}
