//
//  YearlyBreakdownModal.swift
//  Track It
//
//  Created by Michael Knight on 12/26/26.
//


import SwiftUI

struct MuscleGroupItemYearBreakdown: Identifiable, Hashable {
    var id: String
    var year: String
    // each index is the month
    var counts: [[MonthlyMuscleGroupItem]]
    var daysWorked: Int
}

struct MonthlyMuscleGroupItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let color: Color
    var count: Int
    var month: String
}


private struct MonthlyView: View {
    let yearData: [MonthlyMuscleGroupItem]

    var body: some View {
        HStack {
            ForEach(yearData, id: \.self) { monthData in
                Text("\(monthData.count)")
                    .font(.custom("PTSans-NarrowBold", size: 15))
                    .foregroundStyle(.black)
                    .frame(width: 30, height: 30)
                    .background(monthData.color, in: Capsule())
            }
        }
    }
}


struct YearlyBreakdownModal: View {
    @StateObject private var viewModel = HomeViewModel()
    
    @State private var yearStrings: [String] = []
    @State private var exerciseData: [MuscleGroupWorkout] = []
    @State private var breakdownData: [MuscleGroupItemYearBreakdown] = []
    
    func updateCounts() -> Void {
        // keep track of current years found
        
        // loop over all the data, and format it for year, and then month
    
        for exer in viewModel.exercisesMasterList {
            var month = Int(exer.date.split(separator: "/")[0]) ?? 0
            var year = String(exer.date.split(separator: "/")[2])
            let muscleGroup = exer.muscleGroup
            
            if !yearStrings.contains(year) {
                yearStrings.append(year)
                
                // add new object to the breakdowndata array with the new year
                breakdownData.append(
                    .init(id: year, year: year,
                          counts: initMonthlyCountsForYear(),
                          daysWorked: 0
                         )
                )
            }
            
            // find the correct index and update that information for the month and year
            for i in breakdownData.indices {
                if breakdownData[i].year == year {
                    // update the count for the correct month
                    var monthlyCounts = breakdownData[i].counts[month - 1]
                    
                    if let index = monthlyCounts.firstIndex(where: { $0.name == muscleGroup }) {
                        monthlyCounts[index].count += 1
                    }
                    breakdownData[i].counts[month - 1] = monthlyCounts
                }
                
            }
        }
    }
    
    func getDataForYear(year: String) -> [[MonthlyMuscleGroupItem]] {
        var data: [[MonthlyMuscleGroupItem]] = [[]]
        
        // grab the data for the year passed in
        data = breakdownData.first(where: { $0.year == year })?.counts ?? [[]]
        
        return data
    }
    
    func initMonthlyCountsForYear() -> [[MonthlyMuscleGroupItem]] {
        var counts: [[MonthlyMuscleGroupItem]] = [[]]
        
        for i in 0..<12 {
            counts.append(
                [
                    .init(name: "Cardio", color: .cardioAccent, count: 0, month: ""),
                    .init(name: "Legs", color: .legsAccent, count: 0, month: ""),
                    .init(name: "Chest", color: .chestAccent, count: 0, month: ""),
                    .init(name: "Triceps", color: .tricepsAccent, count: 0, month: ""),
                  .init(name: "Abs", color: .absAccent,  count: 0, month: ""),
                  .init(name: "Shoulders", color: .shouldersAccent, count: 0, month: ""),
                  .init(name: "Forearms", color: .forearmsAccent,  count: 0, month: ""),
                  .init(name: "Back", color: .backAccent, count: 0, month: ""),
                  .init(name: "Biceps", color: .bicepsAccent, count: 0, month: "")
                ]
            )
            
        }
        return counts
    }
    
//    func getMonthFromIndex(index: Int) -> String {
//        var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
//        
//        return months[index]
//    }
    
    var body: some View {
        VStack {
            if !breakdownData.isEmpty {
                ScrollView {
                    LazyVStack (spacing: 12) {
                        ForEach(yearStrings, id: \.self) { year in
                            VStack {
                                DisclosureGroup {
                                    VStack {
                                            ForEach(Array(getDataForYear(year: year).enumerated()), id: \.offset) { index, yearData in
                                                Text("\(index)")
                                                    .foregroundStyle(.black)
                                                MonthlyView(yearData: yearData)
                                            }
                                        }
                                } label: {
                                    Text("\(year)")
                                        .font(.custom("Poppins-Bold", size: 30))
                                        .fontWeight(.bold)
                                        .foregroundStyle(.cornflowerBlue)
                                }
                            }
                            .padding(.horizontal, 10)
                        }
                    }
                }
            }
        }
        .onAppear {
            Task {
                try await viewModel.getAllWorkoutData()
                updateCounts()
            }
            
        }
        .frame(height: 680)
    }
    
    
}

#Preview {
    YearlyBreakdownModal()
}
