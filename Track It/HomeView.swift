//
//  HomeView.swift
//  Track It
//
//  Created by Michael Knight on 5/27/26.
//

import SwiftUI
import FirebaseFirestore

var MuscleGroupColorMap: [String: Color] = [
    "Shoulders": .shouldersAccent,
    "Legs": .legsAccent,
    "Triceps": .tricepsAccent,
    "Chest": .chestAccent,
    "Back": .backAccent,
    "Biceps": .bicepsAccent,
    "Cardio": .cardioAccent,
    "Abs": .absAccent,
    "Muscle Group": .black,
    "Forearms": .forearmsAccent
]

struct MuscleGroupItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let color: Color
    var count: Int
}

var muscleGroupsCounts: [MuscleGroupItem] = [
    .init(name: "Cardio", color: .cardioAccent, count:  0),
    .init(name: "Legs", color: .legsAccent, count:  0),
    .init(name: "Chest", color: .chestAccent, count:  0),
    .init(name: "Triceps", color: .tricepsAccent, count:  0),
    .init(name: "Abs", color: .absAccent,  count: 0),
    .init(name: "Shoulders", color: .shouldersAccent, count: 0),
    .init(name: "Forearms", color: .forearmsAccent,  count: 0),
    .init(name: "Back", color: .backAccent, count:  0),
    .init(name: "Biceps", color: .bicepsAccent, count:  0)
]

struct HomeView: View {
    @State private var dateHolder = DateHolder()
    
    @StateObject private var viewModel = HomeViewModel()
    @GestureState private var pressingID: MuscleGroupItem.ID? = nil
    
    @State private var selectedDate: String = ""
    
    @State private var tab: String = "home"
    @State private var xOffset = -116
    @State private var stopWatchActive: Bool = false
    @State private var newSetWeight: String = ""
    @State private var muscleGroupToAddSetTo: String = ""
    @State private var excerciseSetName: String = ""
    
    @State private var currentMeasurements: [Measurement] = []

    @State private var showAddSetModal: Bool = false
    @State private var showAddExerciseModal: Bool = false
    @State private var showAddWorkoutDayMuscleGroup: Bool = false
    @State private var showMeasurementsModal: Bool = false
    @State private var showYearlyBreakdown: Bool = false

    @State private var newMuscleGroup: String = "Muscle Group"
    @State private var newExcercises: [ExcerciseWorkout] = []
    @State private var newExcerciseName: String = ""
    @State private var showMuscleGroupDropdown: Bool = false
    @State var newMuscleGroupWorkout: MuscleGroupWorkout
    @State var muscleGroupsData: [MuscleGroup] = []
    @State private var daysWorkedThisYear: Int = 0
    @State private var currentYear: String = ""
    
    @State private var allExercises: [Excercise] = []

    @StateObject private var stopwatch = Stopwatch()
   

    var timeString: String {
        let minutes = Int(stopwatch.counter) / 60
        let seconds = Int(stopwatch.counter) % 60
        let milliseconds = Int(
            (stopwatch.counter.truncatingRemainder(dividingBy: 1)) * 100
        )

        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
    
    func fetchData() async throws -> Void {
        try await viewModel.getAllWorkoutData()
        allExercises = try await viewModel.getAllExercises()
        try await viewModel.getWorkoutsForDate(date: selectedDate)
        currentMeasurements = try await viewModel.getCurrentMeasurements()
        
        muscleGroupsData = try await viewModel.getMuscleGroupData()
        
        updateCounts()
    }
    
    func updateCounts() -> Void {
        // reset all values
        var datesWorkedForCurrentYear: [String] = []
        daysWorkedThisYear = 0
        for index in muscleGroupsCounts.indices {
            muscleGroupsCounts[index].count = 0
        }
        
        let yearString = Date().formatted(.dateTime.year())
        
        // update the total days worked for this year, and the counts for each muscle group
        for mgw in viewModel.exercisesMasterList {
            if mgw.date.contains(yearString) {
                
                // update the total count
                if !datesWorkedForCurrentYear.contains(mgw.date) {
                    datesWorkedForCurrentYear.append(mgw.date)
                    daysWorkedThisYear += 1
                }
                
                // update the counts for each muscle group
                if let index = muscleGroupsCounts.firstIndex(where: { $0.name == mgw.muscleGroup }) {
                    muscleGroupsCounts[index].count += 1
                }
            }
        }
    }

    // toggle modal buttons
    // here I need to pass in the muscelgroup workout id, and the name of the excercise
    func addNewSet(muscleGroupWorkoutId: String, excerciseName: String) {
        showAddSetModal = true
        muscleGroupToAddSetTo = muscleGroupWorkoutId
        excerciseSetName = excerciseName
    }
    
    func addNewSetData() {
        
        Task {
            try await viewModel.addSetToWorkout(muscleGroupWorkoutId: muscleGroupToAddSetTo, excerciseName: excerciseSetName, setWeight: newSetWeight)
            newSetWeight = ""
            muscleGroupToAddSetTo = ""
            excerciseSetName = ""
            
            // refresh the data
            try await viewModel.getWorkoutsForDate(date: selectedDate)
        }
        
    }
    
    func refreshDataForDay() -> Void {
        Task {
            // refresh the data
            try await fetchData()
        }
    }
    
    func addMuscleStandardMuscleGroupExercises() {
        
        var standardWorkouts = muscleGroupsData.first(where: { $0.name == newMuscleGroup })?.standardWorkout ?? [""]
        
        
        for workout in standardWorkouts {
            newExcercises.append(
                ExcerciseWorkout(
                    name: workout,
                    location: "",
                    muscleGroup: newMuscleGroup,
                    sets: [],
                    isAddedIn: true
                )
            )
        }
    }
    
    func addNewMuscleGroup() { showAddWorkoutDayMuscleGroup = true }
    func addNewExcercise() { showAddExerciseModal = true }
    
    func deleteMuscleGroupWorkout(id: String) {
        Task {
            try await viewModel.getWorkoutsForDate(date: selectedDate)
        }
    }

    func changeSelectedDate(date: String) -> Void {
        selectedDate = date
        Task {
            try await viewModel.getWorkoutsForDate(date: date)
        }
    }
    
    private var sortedGroups: [String] {
        MuscleGroupColorMap.keys.sorted()
    }
    
    var body: some View {
        ZStack {
            Color(.backgroundBlue)
            VStack {
                if tab == "home" {
                    HStack {
                        ZStack {
                            VStack {
                                
                            }
                            .frame(width: 345, height: 30)
                            .background(.skyBlue)
                            .cornerRadius(18)
                            .offset(y: 100)
                            HStack {
                                Button {
                                    stopwatch.reset()
                                } label: {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 30))
                                        .foregroundStyle(.accentGrey)
                                }
                                .frame(width: 60, height: 60)
                                .background(.accentGrey.opacity(0.5))
                                .clipShape(Capsule())
                                
                                HStack {
                                    Text(timeString)
                                        .font(.custom("PTSans-NarrowBold", size: 50))
                                        .foregroundStyle(.steelBlue)
                                }
                                .frame(width: 200, height: 70)
                                //.background(.accent)
                                .cornerRadius(10)
                                .sensoryFeedback(
                                    .impact(weight: .heavy),
                                    trigger: stopwatch.isRunning
                                )
                                
                                Button {
                                    withAnimation(.smooth(duration: 0.2)) {
                                        if stopwatch.isRunning {
                                            stopwatch.pause()
                                        } else {
                                            stopwatch.start()
                                        }
                                    }
                                } label: {
                                    Image(
                                        systemName: !stopwatch.isRunning
                                        ? "play.fill" : "xmark"
                                    )
                                    .font(.system(size: 30))
                                    .foregroundStyle(
                                        !stopwatch.isRunning
                                        ? Color.green : .red.opacity(0.8)
                                    )
                                }
                                .frame(width: 60, height: 60)
                                .background(
                                    !stopwatch.isRunning
                                    ? Color.green.opacity(0.3) : .red.opacity(0.2)
                                )
                                .clipShape(Capsule())
                                .sensoryFeedback(
                                    .impact(weight: .heavy),
                                    trigger: stopwatch.isRunning
                                )
                                
                            }
                            .frame(width: 349, height: 80)
                            .background(.darkBlue)
                            .cornerRadius(12)
                            .offset(y: 70)
                            
                        }
                        Button(action: {
                            withAnimation(.smooth(duration: 0.6, extraBounce: 0.2))
                            {
                                showMeasurementsModal.toggle()
                            }
                        }) {
                            Image(systemName: "pencil.and.ruler")
                                .font(.system(size: 40))
                                .foregroundStyle(.white)
                            
                        }
                        .sensoryFeedback(.impact(weight: .light), trigger: tab)
                        .offset(y: 70)
                    }
                }
                Spacer()
                if tab == "home" {
                    ScrollView {
                        HStack {
                            HStack {
                                Text("Total Workouts for")
                                    .foregroundStyle(.white)
                                    .font(.custom("PTSans-NarrowBold", size: 25))
                                Text("\(currentYear): ")
                                    .foregroundStyle(.white)
                                    .font(.custom("PTSans-NarrowBold", size: 25))
                                    .padding(.leading, -5)
                                    .onTapGesture {
                                        showYearlyBreakdown = true
                                    }
                                Text("\(daysWorkedThisYear)")
                                    .foregroundStyle(.white)
                                    .font(.custom("PTSans-NarrowBold", size: 25))
                                Spacer()
                            }
                        Spacer()
                        }
                        .padding(.leading, 33)
                        .padding(.top, -5)
                        .padding(.bottom, -5)
                        HStack{
                            ForEach(muscleGroupsCounts, id: \.id) { item in
                                let isThisItemPressed = pressingID == item.id
                                
                                Rectangle()
                                    .fill(item.color)
                                    .frame(width: 35, height: 35)
                                    .clipShape(Capsule())
                                    .overlay {
                                        Text("\(item.count)")
                                            .foregroundStyle(.black)
                                            .font(.custom("PTSans-NarrowBold", size: 20))
                                    }
                                    .overlay(alignment: .top) {
                                        if isThisItemPressed {
                                            Text(item.name)
                                                .font(.caption2.weight(.semibold))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(.ultraThinMaterial, in: Capsule())
                                                .offset(y: -30)
                                                .allowsHitTesting(false)
                                                .transition(.opacity)
                                                .frame(width: 200)
                                        }
                                    }
                                    .gesture(
                                        LongPressGesture(minimumDuration: 1)
                                            .updating($pressingID) { currentState, state, _ in
                                                if currentState {
                                                    state = item.id
                                                }
                                            }
                                    )
                                    .animation(.easeInOut(duration: 0.15), value: pressingID)
                            }
                        }
                        .padding(.bottom, -12)
                        CalendarView(changeDate: changeSelectedDate, workoutData: viewModel.exercisesMasterList, selectedDate: selectedDate)
                            .frame(width: 430)
                            .environmentObject(dateHolder)
                            .padding(.top, 25)
                        WorkoutDayView(
                            addNewSet: addNewSet,
                            addNewMuscleGroup: addNewMuscleGroup,
                            workoutData: $viewModel.exercisesForToday,
                            selectedDate: selectedDate,
                            deleteMuscleGroupWorkout: deleteMuscleGroupWorkout,
                            allExercises: $allExercises,
                            refreshDataForDay: refreshDataForDay
                        )
                        .padding(.top, 30)
                        .padding(.bottom, 10)
                    }
                    .frame(width: 450, height: 720)
                    //.background(.primaryBlue)
                    .cornerRadius(10)
                } else if tab == "chart" {
                    VStack {
                        ChartView()
                    }
                    .frame(width: 430, height: 900)
                    .padding(.top, -200)
                } else if tab == "settings" {
                    VStack {
                        SettingsView()
                    }
                    .frame(width: 430, height: 900)
                    .padding(.top, -200)
                } else if tab == "search" {
                    VStack {
                        SearchView()
                    }
                    .frame(width: 430, height: 900)
                    .padding(.top, -200)
                }
                HStack {
                    Button(action: {
                        withAnimation(.smooth(duration: 0.3, extraBounce: 0.4))
                        {
                            tab = "home"
                            xOffset = -116
                            Task {
                                try await fetchData()
                            }
                        }
                    }) {
                        if tab == "home" {
                            Image(systemName: "house")
                                .font(.system(size: 20))
                                .foregroundStyle(.pinkAccent)
                        } else {
                            Image(systemName: "house")
                                .font(.system(size: 20))
                                .foregroundStyle(.skyBlue)
                        }
                    }
                    .frame(width: 50, height: 40)
                    .cornerRadius(50)
                    .sensoryFeedback(.impact(weight: .light), trigger: tab)
                    
                    Button(action: {
                        withAnimation(.smooth(duration: 0.3, extraBounce: 0.4))
                        {
                            tab = "add"
                            xOffset = -58
                        }
                    }) {
                        if tab == "add" {
                            Image(systemName: "plus")
                                .font(.system(size: 20))
                                .foregroundStyle(.pinkAccent)
                        } else {
                            Image(systemName: "plus")
                                .font(.system(size: 20))
                                .foregroundStyle(.skyBlue)
                        }
                    }
                    .frame(width: 50, height: 40)
                    .cornerRadius(50)
                    .sensoryFeedback(.impact(weight: .light), trigger: tab)
                    
                    Button(action: {
                        withAnimation(.smooth(duration: 0.3, extraBounce: 0.4))
                        {
                            tab = "chart"
                            xOffset = 0
                        }
                    }) {
                        if tab == "chart" {
                            Image(systemName: "chart.xyaxis.line")
                                .font(.system(size: 20))
                                .foregroundStyle(.pinkAccent)
                        } else {
                            Image(systemName: "chart.xyaxis.line")
                                .font(.system(size: 20))
                                .foregroundStyle(.skyBlue)
                        }
                    }
                    .frame(width: 50, height: 40)
                    .cornerRadius(50)
                    .sensoryFeedback(.impact(weight: .light), trigger: tab)
                    
                    Button(action: {
                        withAnimation(.smooth(duration: 0.3, extraBounce: 0.4))
                        {
                            tab = "search"
                            xOffset = 59
                        }
                    }) {
                        if tab == "search" {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 20))
                                .foregroundStyle(.pinkAccent)
                        } else {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 20))
                                .foregroundStyle(.skyBlue)
                        }
                    }
                    .frame(width: 50, height: 40)
                    .cornerRadius(50)
                    .sensoryFeedback(.impact(weight: .light), trigger: tab)
                    
                    Button(action: {
                        withAnimation(.smooth(duration: 0.3, extraBounce: 0.4))
                        {
                            tab = "settings"
                            xOffset = 116
                        }
                    }) {
                        if tab == "settings" {
                            Image(systemName: "gear")
                                .font(.system(size: 20))
                                .foregroundStyle(.pinkAccent)
                        } else {
                            Image(systemName: "gear")
                                .font(.system(size: 20))
                                .foregroundStyle(.skyBlue)
                        }
                    }
                    .frame(width: 50, height: 40)
                    .cornerRadius(50)
                    .sensoryFeedback(.impact(weight: .light), trigger: tab)
                }
                .frame(width: 300, height: 60)
                .background(.darkBlue)
                .cornerRadius(30)
                .shadow(
                    color: .white.opacity(0.9),
                    radius: 4,
                    x: 0,
                    y: 0
                )
                .padding(.top, -30)
                
                Rectangle()
                    .fill(.pinkAccent.opacity(0.3))
                    .frame(width: 50, height: 40)
                    .cornerRadius(50)
                    .offset(x: CGFloat(xOffset), y: -58)
                
                
            }
            if showAddSetModal {
                AddSetModalView(newSetWeight: $newSetWeight, showAddSetModal: $showAddSetModal, addNewSetData: addNewSetData)
            } else if showAddWorkoutDayMuscleGroup {
                VStack {
                    VStack {
                        HStack(alignment: .top) {
                            VStack {
                                Spacer()
                                Rectangle()
                                    .fill(
                                        Color(
                                            MuscleGroupColorMap[newMuscleGroup]
                                            ?? .gray
                                        )
                                    )
                                    .frame(width: 20)
                                    .cornerRadius(20)
                                    .padding(.leading, 10)
                                Spacer()
                            }
                            
                            VStack(alignment: .leading) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        HStack {
                                            Text(newMuscleGroup)
                                                .font(
                                                    .custom(
                                                        "PTSans-Narrow",
                                                        size: 30
                                                    )
                                                )
                                                .foregroundStyle(.white)
                                                .padding(.leading, 20)
                                                .padding(.trailing, 20)
                                                .onTapGesture {
                                                    showMuscleGroupDropdown = true;
                                                }
                                                .background(.darkBlue)
                                                .cornerRadius(5)
                                            Spacer()
                                        }
                                        
                                    }
                                    .frame(width: 220)
                                    .padding(5)
                                    .overlay(
                                        showMuscleGroupDropdown ?
                                        ScrollView {
                                            VStack {
                                                ForEach(
                                                    MuscleGroupColorMap.sorted(by: {
                                                        $0.key < $1.key
                                                    }),
                                                    id: \.key
                                                ) {
                                                    muscleGroup in
                                                    if muscleGroup.key != "Muscle Group" {
                                                        HStack {
                                                            Rectangle()
                                                                .fill(
                                                                    Color(
                                                                        muscleGroup.value
                                                                    )
                                                                )
                                                                .frame(width: 10)
                                                            Text(muscleGroup.key)
                                                                .font(
                                                                    .custom(
                                                                        "PTSans-Narrow",
                                                                        size: 30
                                                                    )
                                                                )
                                                                .padding(.leading, 5)
                                                                .padding(.trailing, 5)
                                                                .padding(.top, -5)
                                                                .foregroundStyle(.darkBlue)
                                                            Spacer()
                                                        }
                                                        .frame(height: 40)
                                                        .onTapGesture {
                                                            showMuscleGroupDropdown = false;
                                                            newMuscleGroup = muscleGroup.key
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                            .frame(width: 200, height: 200)
                                            .background(.white)
                                            .clipShape(
                                                UnevenRoundedRectangle(
                                                    topLeadingRadius: 10,
                                                    bottomLeadingRadius: 10,
                                                    bottomTrailingRadius: 10,
                                                    topTrailingRadius: 10
                                                )
                                            )
                                            .offset(x: -10, y: 125)
                                        :
                                            nil
                                        
                                    )
                                    Button {
                                        addMuscleStandardMuscleGroupExercises()
                                    } label: {
                                        Text("Standard")
                                            .font(
                                                .custom(
                                                    "PTSans-NarrowBold",
                                                    size: 18
                                                )
                                            )
                                            .foregroundStyle(.brown)
                                    }
                                    .padding(.top, 5)
                                    .padding(.leading, -15)
                                    .padding(.trailing, 10)
                                    Button {
                                        newExcercises.insert(
                                            ExcerciseWorkout(
                                                name: newExcerciseName,
                                                location: "",
                                                muscleGroup: newMuscleGroup,
                                                sets: [],
                                                isAddedIn: false
                                            ),
                                            at: 0
                                        )
                                    } label: {
                                        Text("New")
                                            .font(
                                                .custom(
                                                    "PTSans-NarrowBold",
                                                    size: 18
                                                )
                                            )
                                            .foregroundStyle(.steelBlue)
                                    }
                                    .padding(.top, 5)
                                }
                                ScrollView {
                                    ForEach($newExcercises, id: \.self) {
                                        $excercise in
                                        VStack {
                                            if excercise.isAddedIn {
                                                HStack {
                                                    Text(excercise.name)
                                                        .font(
                                                            .custom(
                                                                "Inder-Regular",
                                                                size: 18
                                                            )
                                                        )
                                                        .foregroundStyle(
                                                            .darkBlue
                                                        )
                                                        .padding(.leading, 10)
                                                        .padding(.top, 10)
                                                    Spacer()
                                                    Button {
                                                        if let index = newExcercises.firstIndex(of: excercise) {
                                                            newExcercises.remove(at: index)
                                                        }
                                                    } label: {
                                                        Image(
                                                            systemName:
                                                                "trash"
                                                        )
                                                        .font(.system(size: 20))
                                                        .foregroundStyle(.red.opacity(0.5))
                                                        .padding(.top, 10)
                                                        .padding(.trailing, 5)
                                                    }
                                                }
                                            } else {
                                                HStack {
                                                    VStack {
                                                        Menu {
                                                            ForEach(allExercises.filter{ $0.muscleGroup == newMuscleGroup}, id: \.self) { exer in
                                                                Button {
                                                                    newExcerciseName = exer.name
                                                                } label: {
                                                                    Text(exer.name)
                                                                }
                                                            }
                                                        } label: {
                                                            HStack {
                                                                Text(newExcerciseName)
                                                                    .frame(height: 40)
                                                                    .foregroundStyle(.black)
                                                                    .font(
                                                                        .custom("Inder-Regular", size: 18)
                                                                    )
                                                                Spacer()
                                                            }
                                                            .frame(width: 300)
                                                            .padding(.leading, 10)
                                                        }
                                                    }
                                                    .frame(
                                                        width: 300,
                                                        height: 30
                                                    )
                                                    .background(
                                                        Color.gray.brightness(
                                                            0.30
                                                        )
                                                    )
                                                    .foregroundStyle(.darkBlue)
                                                    .cornerRadius(10)
                                                    .padding(.leading, 5)
                                                    .padding(.top, 5)
                                                    Spacer()
                                                }
                                            }
                                            if excercise.isAddedIn {
                                                Spacer()
                                            } else {
                                                HStack {
                                                    Spacer()
                                                    HStack(spacing: 30) {
                                                        Button {
                                                            newExcercises
                                                                .removeFirst()
                                                            newExcerciseName =
                                                            ""
                                                        } label: {
                                                            Text("Cancel")
                                                                .font(
                                                                    .custom(
                                                                        "Inder-Regular",
                                                                        size: 18
                                                                    )
                                                                )
                                                                .foregroundStyle(
                                                                    .red
                                                                )
                                                        }
                                                        Button {
                                                            // save it to the database.
                                                            // I need the id
                                                            excercise.isAddedIn =
                                                            true
                                                            excercise.name =
                                                            newExcerciseName
                                                            newExcerciseName =
                                                            ""
                                                            
                                                            refreshDataForDay()
                                                        } label: {
                                                            Text("Save")
                                                                .font(
                                                                    .custom(
                                                                        "Inder-Regular",
                                                                        size: 18
                                                                    )
                                                                )
                                                                .foregroundStyle(
                                                                    newExcerciseName
                                                                    != ""
                                                                    ? .blue
                                                                    : .gray
                                                                )
                                                            
                                                        }
                                                        .disabled(
                                                            newExcerciseName
                                                            == ""
                                                        )
                                                    }
                                                    .padding(.trailing, 10)
                                                    .padding(.bottom, 5)
                                                }
                                            }
                                        }
                                        .frame(width: 330, height: 70)
                                        .background(
                                            excercise.isAddedIn
                                            ? .white : .offWhite
                                        )
                                        .cornerRadius(10)
                                        .shadow(
                                            color: Color.black.opacity(0.4),
                                            radius: 2,
                                            x: 1,
                                            y: 2
                                        )
                                        .padding(.trailing, 5)
                                        .padding(.leading, 5)
                                        .padding(.top, 5)
                                    }
                                }
                                .padding(.top, 5)
                                .padding(.bottom, 20)
                            }
                            Spacer()
                            
                        }
                        .frame(width: 380, height: 400)
                        .background(.offWhite)
                        .clipShape(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 10,
                                bottomLeadingRadius: 10,
                                bottomTrailingRadius: 10,
                                topTrailingRadius: 10
                            )
                        )
                        
                        HStack {
                            Button {
                                showAddWorkoutDayMuscleGroup = false
                            } label: {
                                Text("Delete")
                                    .foregroundStyle(
                                        Color(
                                            red: 195 / 255,
                                            green: 27 / 255,
                                            blue: 4 / 255
                                        )
                                    )
                                    .font(.custom("Inder-Regular", size: 23))
                            }
                            .frame(width: 150)
                            .padding(.trailing, 20)
                            Rectangle()
                                .fill(Color.black.opacity(0.3))
                                .frame(width: 1, height: 70)
                                .padding(.top, 10)
                            Button {
                                showAddWorkoutDayMuscleGroup = false
                                newMuscleGroupWorkout =
                                MuscleGroupWorkout(id: "-1", muscleGroup: newMuscleGroup, exercises: newExcercises, date: selectedDate)
                                
                                newMuscleGroup = "Muscle Group"
                                newExcercises = []
                                
                                Task {
                                    
                                    try await viewModel.addNewWorkoutDay(workout: newMuscleGroupWorkout)
                                    
                                    // try await viewModel.getWorkoutsForDate(date: selectedDate)
                                }
                            } label: {
                                Text("Save")
                                    .font(.custom("Inder-Regular", size: 23))
                                    .foregroundStyle(newMuscleGroup == "Muscle Group" ? .gray : .primaryBlue)
                            }
                            .frame(width: 150)
                            .padding(.leading, 10)
                            .disabled(newMuscleGroup == "Muscle Group")
                        }
                        .frame(width: 300, height: 60)
                    }
                    .frame(width: 400, height: 500)
                    .background(.white)
                    .cornerRadius(20)
                    .offset(x: 0, y: 50)
                    .shadow(
                        color: .white.opacity(0.9),
                        radius: 4,
                        x: 0,
                        y: 0
                    )
                }
                .frame(width: 600, height: 1000)
                .background(.black.opacity(0.7))
            }
            
            VStack {
                AddItem()
            }
            .frame(height: 1000)
            .offset(x: 0, y: tab == "add" ? 110 : 2000)
            .opacity(tab == "add" ? 1 : 0.2)
           // if (showMeasurementsModal) {
                
                VStack {
                    MeasurementView(measurements: currentMeasurements)
                }
                .frame(width: 600, height: 1000)
                .offset(x: showMeasurementsModal ? 30 : 2000, y: -10)
            //}
            
                VStack {
                    YearlyBreakdownModal()
                    HStack {
                        Spacer()
                        Button{
                            showYearlyBreakdown = false
                        } label: {
                            Text("Close")
                                .font(.custom("Inder-Regular", size: 25))
                                .foregroundStyle(.darkBlue)
                        }
                        .padding(.trailing, 15)
                        .padding(.bottom, 5)
                    }
                }
                .frame(width: 430, height: 730)
                .background(.white)
                .cornerRadius(10)
                .offset(x: showYearlyBreakdown ? 0 : 2000, y: 20)
        }
        .edgesIgnoringSafeArea(.all)
        .frame(width: 400, height: 1000)
        .onAppear() {
            muscleGroupToAddSetTo = ""
            excerciseSetName = ""
            showYearlyBreakdown = false
            let dateStr = CalendarHelper().formattedDate()
            selectedDate = dateStr
            currentYear = Date().formatted(.dateTime.year())

            Task {
               try await fetchData()
            }
        }
    }
}

#Preview {
    HomeView(newMuscleGroupWorkout: MockMuscleGroupWorkout().mockDataList[0])
}
