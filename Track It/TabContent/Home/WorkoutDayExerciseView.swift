//
//  WorkoutDayExercise.swift
//  Track It
//
//  Created by Michael Knight on 6/1/26.
//

import SwiftUI

struct WorkoutDayExerciseView: View {
    @StateObject private var viewModel = HomeViewModel()
    let addNewSet: (String, String) -> Void
    @State var showModal: Bool = true
    @State private var showNewWeightModal: Bool = false
    @Binding var excercise: ExcerciseWorkout
    @State var muscleGroupWorkoutId: String
    @State private var newStartingWeight: String = ""
    
    @State private var excercisesList: [Excercise] = []
    let refreshDataForDay: () -> Void

    func getStartingWeightForExcercise(name: String) -> String {
        return excercisesList.first(where: { $0.name == name})?.startingWeight ?? ""
    }
    
    func getStartingWeightDateForExcercise(name: String) -> String {
        return excercisesList.first(where: { $0.name == name})?.startingWeightDate.formatted() ?? ""
    }
    
    func updateStartingWeightForExcercise() {
        Task {
            try await viewModel.updateStartingWeightForExcercise(name: excercise.name, newWeight: newStartingWeight)
            
            refreshDataForDay()
        }
    }
    
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    HStack {
                        Text(excercise.name)
                            .font(
                                .custom("Inder-Regular", size: 18)
                            )
                            .foregroundStyle(.darkBlue)
                            .padding(.leading, 10)
                            .padding(.top, 10)
                    }
                    Spacer()
                    Button {
                        Task {
                            try await viewModel.removeExerciseFromDay(id: muscleGroupWorkoutId, exerciseName: excercise.name)
                            
                            refreshDataForDay()
                        }
                    } label: {
                        Image(
                            systemName:
                                "trash"
                        )
                        .font(.system(size: 20))
                        .foregroundStyle(.red.opacity(0.5))
                        .padding(.top, 15)
                        .padding(.trailing, 5)
                    }
                }
                HStack {
                    if showNewWeightModal {
                        VStack {
                            TextField(newStartingWeight, text: $newStartingWeight)
                                .font(
                                    .custom("Inder-Regular", size: 15)
                                )
                                .foregroundStyle(.black)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 10)
                        }
                        .frame( width: 50, height: 30)
                        .background(.grayBlue)
                        .cornerRadius(5)
                        .padding(.leading, 15)
                        .shadow(
                            color: Color.black.opacity(0.4),
                            radius: 2,
                            x: 1,
                            y: 2
                        )
                        Button {
                            showNewWeightModal = false
                            updateStartingWeightForExcercise()
                        } label: {
                            Text("SAVE")
                                .font(.custom("Inder-Regular", size: 15))
                        }
                        .padding(.leading, 20)
                        .padding(.trailing, 10)
                        Button {
                            showNewWeightModal = false
                        } label: {
                            Text("CANCEL")
                                .font(.custom("Inder-Regular", size: 15))
                                .foregroundStyle(.red)
                        }
                        Spacer()
                    } else {
                        VStack {
                            Text(getStartingWeightForExcercise(name: excercise.name))
                                .font(
                                    .custom("Inder-Regular", size: 15)
                                )
                                .foregroundStyle(.black)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 10)
                        }
                        .frame( width: 55, height: 30)
                        .background(.grayBlue)
                        .cornerRadius(5)
                        .padding(.leading, 15)
                        .shadow(
                            color: Color.black.opacity(0.4),
                            radius: 2,
                            x: 1,
                            y: 2
                        )
                        .onTapGesture {
                            newStartingWeight = getStartingWeightForExcercise(name: excercise.name)
                            showNewWeightModal = true
                        }
                        VStack {
                            Text(getStartingWeightDateForExcercise(name: excercise.name))
                                .font(
                                    .custom("Inder-Regular", size: 15)
                                )
                                .foregroundStyle(.gray)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 10)
                        }
                        .frame(height: 30)
                        Spacer()
                    }
                }
                .padding(.top, -10)
                .padding(.bottom, 10)
                .onTapGesture {
                    
                }
                HStack(spacing: 30) {
                    ScrollView(.horizontal) {
                        HStack(spacing: 0) {
                            ForEach(excercise.sets, id: \.self) {
                                excerciseSet in
                                VStack {
                                    Text(excerciseSet)
                                        .font(
                                            .custom(
                                                "Inder-Regular",
                                                size: 18
                                            )
                                        )
                                        .foregroundStyle(.white)
                                }
                                .frame(width: 60, height: 30)
                                .background(.brown)
                                .cornerRadius(12)
                                .padding(.leading, 5)
                                
                            }
                            Spacer()
                        }
                    }
                    .frame(width: 250, height: 35)
                    .padding(.trailing, 10)
                    Button {
                        addNewSet(muscleGroupWorkoutId, excercise.name)
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(.darkBlue)
                            .font(.system(size: 20))
                    }
                    //Spacer()
                }
                .padding(.bottom, 10)
            }
            .frame(width: 320, height: 130)
            .background(.white)
            .cornerRadius(10)
            .shadow(
                color: Color.black.opacity(0.4),
                radius: 2,
                x: 1,
                y: 2
            )
            .padding(.trailing, 10)
            .padding(.leading, 10)
            .padding(.bottom, 5)
        }.onAppear {
            Task {
                excercisesList = try await viewModel.getAllExercises()
            }
        }
    }
}

#Preview {
    WorkoutDayExerciseView(
        addNewSet: {_, _ in },
        excercise: .constant(ex2),
        muscleGroupWorkoutId: "",
        refreshDataForDay: {}
    )
}
