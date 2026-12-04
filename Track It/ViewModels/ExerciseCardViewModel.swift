//
//  ExerciseCardViewModel.swift
//  Track It
//
//  Created by Michael Knight on 7/31/26.
//
import Foundation
import Observation
internal import Combine

class ExerciseCardViewModel: ObservableObject  {
    @Published var exercises: [Excercise] = []
    @Published var exercisesMasterList: [MuscleGroupWorkout] = []
    
    func getAllExercises() async throws -> [Excercise] {
        var exercises: [Excercise] = []
        do {
            exercises = try await ExcercisesAPI.shared.getAllExcercises()
        }
        
        return exercises
    }
    
    func getAllWorkoutData() async throws -> [MuscleGroupWorkout] {
        do {
            self.exercisesMasterList = try await MuscleGroupWorkoutsAPI.shared.getAllMuscleGroupWorkouts()
        } catch {
            print("error fetching workouts")
        }
        
        return self.exercisesMasterList
    }
    
    func getAllMeasurements() async throws -> [Measurement] {
        var measurements: [Measurement] = []
        
        do {
            measurements = try await WeightAPI.shared.getCurrentMeasurements()
        } catch {
            print("error fetching workouts")
        }
        
        return measurements
    }
    
    func getAllMuscleGroups() async throws -> [MuscleGroup] {
        var muscleGroups: [MuscleGroup] = []
        
        do {
            muscleGroups = try await MuscleGroupsAPI.shared.getAllMuscleGroups()
        } catch {
            print("error fetching muscle groups")
        }
        
        return muscleGroups
    }
    
    
    func removeExerciseFromStandardWorkout(exercise: String, muscleGroup: String) async throws -> Void {
        do {
            try await MuscleGroupsAPI.shared.removeExerciseFromStandardWorkout(exercise: exercise, muscleGroup: muscleGroup)
        } catch {
            
        }
    }
    
    func addExerciseFromStandardWorkout(exercise: String, muscleGroup: String) async throws -> Void {
        do {
            try await MuscleGroupsAPI.shared.addExerciseFromStandardWorkout(exercise: exercise, muscleGroup: muscleGroup)
        } catch {
            
        }
    }
}
