//
//  SettingsView.swift
//  Track It
//
//  Created by Michael Knight on 10/3/26.
//

import SwiftUI

struct SettingsView: View {
    
    var MuscleGroups: [String] = [
        "Shoulders",
        "Legs",
        "Triceps",
        "Chest",
        "Back",
        "Biceps",
        "Cardio",
        "Abs",
        "Forearms"
    ]
    
    @StateObject private var viewModel = ExerciseCardViewModel()
    @StateObject private var homeViewModel = HomeViewModel()

    @State private var exercises: [Excercise] = []
    @State private var showEditModal: Bool = false
    @State private var chosenExName: String = ""
    @State private var chosenExWeight: String = ""
    @State private var showTodoListModal: Bool = false

    @State private var csvFileURL: URL?
    @State private var Workouts: [MuscleGroupWorkout] = []
    @State private var MuscleGroupData: [MuscleGroup] = []

    
    let headers = ["ID", "JSON"]
    
    func formatCSV() -> String {
               
        var csvString = ""
                
        // Escape helper for commas, quotes, and newlines
        func sanitize(_ field: String) -> String {
            if field.contains(",") || field.contains("\"") || field.contains("\n") {
                let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
                return "\"\(escaped)\""
            }
            return field
        }
        
        // Append Header Row
        let headerRow = headers.map { sanitize($0) }.joined(separator: ",")
        csvString.append(headerRow + "\n")
        
        // Append Data Rows
        for wrkout in Workouts {
            do {
                let encoder = JSONEncoder()
                let jsonData = try encoder.encode(wrkout)
                let jsonString = String(data: jsonData, encoding: .utf8)
                
                let row = ["\(wrkout.id)", jsonString]
                let rowString = row.map { sanitize($0!) }.joined(separator: ",")
                csvString.append(rowString + "\n")
            } catch {
                print("Failed to convert to JSON: \(error.localizedDescription)")
            }
        }
        
        return csvString
    }
    
    func generateCSV() -> URL? {
        let csvDataString = formatCSV()
                        
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent("musclegroupworkouts.csv")
                
        do {
            try csvDataString.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Failed to save CSV file: \(error.localizedDescription)")
            return nil
        }
    }
    
    
    func fetchData() async throws -> Void {
        exercises = try await viewModel.getAllExercises()
        Workouts = try await homeViewModel.getAllWorkoutData()
        try await fetchMuscleGroupData()
    }
    
    func fetchMuscleGroupData() async throws -> Void {
        MuscleGroupData = try await viewModel.getAllMuscleGroups()
    }
    
    func getStandardWorkoutForMuscleGroup(muscleGroup: String) -> [String] {
        return MuscleGroupData.first(where: { $0.name == muscleGroup })?.standardWorkout ?? [""]
    }
    
    func filterExcercises(muscle: String) -> [Excercise] {
        let ex = exercises.filter { $0.muscleGroup == muscle}
        return ex
    }
    
    var body: some View {
        ZStack {
            VStack {
                Color(.backgroundBlue)
            }
            .frame(width: 500, height: 1500)
            VStack {
                HStack(spacing: 100) {
                    Text("Settings")
                        .font(.custom("PTSans-Narrow", size: 55))
                        .padding(.top, 20)
                        .foregroundStyle(.black)
                    VStack {
                        HStack {
                            Button {
                                withAnimation(.smooth(duration: 0.4, extraBounce: 0.2))
                                {
                                    showTodoListModal.toggle()
                                }
                            } label: {
                                Label("", systemImage: "list.bullet")
                                    .foregroundColor(.black)
                                    .cornerRadius(10)
                                .font(Font.system(size: 45))                        }
                            if let fileURL = generateCSV() {
                                ShareLink(item: fileURL, preview: SharePreview("Export CSV Data")) {
                                    Label("", systemImage: "arrow.down.to.line")
                                        .foregroundColor(.black)
                                        .cornerRadius(10)
                                        .font(Font.system(size: 35))
                                }
                            } else {
                                Text("Error preparing CSV file")
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                    }
                    .background(.absAccent)
                    .cornerRadius(10)
                    .padding(.top, 20)
                    .shadow(
                        color: .white.opacity(0.9),
                        radius: 2,
                        x: 0,
                        y: 0
                    )
                }
                ScrollView {
                    LazyVStack (spacing: 12) {
                        ForEach(MuscleGroups, id: \.self) { muscle in
                            VStack {
                                DisclosureGroup {
                                    ForEach(filterExcercises(muscle: muscle), id: \.self) { excercise in
                                        HStack {
                                            Text(excercise.name)
                                                .font(.custom("Poppins-Regular", size: 20))
                                                .onTapGesture {
                                                    showEditModal = true
                                                    chosenExName = excercise.name
                                                    chosenExWeight = excercise.startingWeight
                                                }
                                                .foregroundStyle(.black)

                                            Spacer()
                                            Text(excercise.startingWeight)
                                                .font(.custom("Poppins-Bold", size: 25))
                                                .foregroundStyle(.black)
                                        }
                                        .padding(.bottom, 2)
                                    }
                                    
                                    VStack {
                                        HStack {
                                            Text("Standard Workout").foregroundStyle(.black)
                                                .padding(.leading, 10)
                                                .font(.custom("Poppins-Bold", size: 25))
                                            Spacer()
                                            Menu {
                                                ForEach(exercises.filter{ $0.muscleGroup == muscle}, id: \.self) { exer in
                                                    Button {
                                                        Task {
                                                            try await viewModel.addExerciseFromStandardWorkout(exercise: exer.name, muscleGroup: muscle)
                                                            
                                                            try await fetchMuscleGroupData()
                                                        }
                                                    } label: {
                                                        Text(exer.name)
                                                    }
                                                }
                                            } label: {
                                                
                                                Image(systemName: "plus")
                                                    .font(.system(size: 26))
                                                    .foregroundStyle(.backgroundBlue)
                                                    .padding(.trailing, 8)
                                                    .padding(.top, 3)
                                            }
                                        }
                                        .padding(.top, 10)
                                        ForEach(getStandardWorkoutForMuscleGroup(muscleGroup: muscle), id: \.self) { wrk in
                                            HStack {
                                                Text(wrk).foregroundStyle(.black)
                                                    .padding(.leading, 15)
                                                    .font(.custom("Poppins-Regular", size: 20))

                                                Spacer()
                                                Image(
                                                    systemName:
                                                        "trash"
                                                )
                                                .font(.system(size: 20))
                                                .foregroundStyle(.red.opacity(0.9))
                                                .padding(.top, 10)
                                                .padding(.trailing, 15)
                                                .onTapGesture {
                                                    Task {
                                                        try await viewModel.removeExerciseFromStandardWorkout(exercise: wrk, muscleGroup: muscle)
                                                        
                                                        try await fetchMuscleGroupData()
                                                        
                                                    }
                                                }
                                            }
                                            .padding(.bottom, 5)
                                        }
                                    }
                                    .frame(width: 370)
                                    .background(.brown)
                                    .cornerRadius(10)
                                    .padding(.bottom, 10)
                                    .padding(.leading, -10)
                                    
                                } label: {
                                    HStack {
                                        VStack {
                                            Rectangle()
                                                .fill(MuscleGroupColorMap[muscle] ?? .darkBlue)
                                                .frame(width: 10, height: 10)
                                                .cornerRadius(20)
                                                .padding(.leading, -2)
                                        }
                                        Text("\(muscle)")
                                            .font(.custom("Poppins-Bold", size: 30))
                                            .fontWeight(.bold)
                                            .foregroundStyle(.cornflowerBlue)
                                    }
                                    .frame(height: 60)
                                    
                                }
                                .frame(width: 380)
                                .padding(.trailing, 20)
                                .padding(.leading, 20)
                            }
                            .frame(width: 400)
                            .background(.white)
                            .cornerRadius(10)
                            .listRowBackground(Color.clear)
                            
                        }
                        .frame(width: 400)
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
                .frame(width: 500, height: 700)
            }
            
            VStack {
                ToDoListModal()
            }
            .frame(width: 600, height: 1000)
            .offset(x: showTodoListModal ? 0 : 2000, y: 60)
            
            if showEditModal {
                EditExcerciseDetailsModalView(name: $chosenExName, startingWeight: $chosenExWeight, showEditModal: $showEditModal, updateDetails: {})
            }

        }
        .task {
            do {
                try await fetchData()
            } catch {
                
            }
        }
    }
}

#Preview {
    SettingsView()
}
