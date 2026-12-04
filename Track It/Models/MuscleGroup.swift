//
//  MuscleGroup.swift
//  Track It
//
//  Created by Michael Knight on 5/30/26.
//

import Foundation

struct MockMuscleGrpData {
    let muscleGroupList: [MuscleGroup] = [
        MuscleGroup(id: "1", name: "Legs", standardWorkout: ["Leg Press"]),
        MuscleGroup(id: "2", name: "Triceps", standardWorkout: ["Close Grip Bench"]),
        MuscleGroup(id: "3", name: "Biceps", standardWorkout: ["Chin ups"])
    ]
}

struct MuscleGroup: Codable {
    var id: String
    var name: String
    var standardWorkout: [String]
}
