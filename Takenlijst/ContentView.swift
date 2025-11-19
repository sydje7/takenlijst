//
//  ContentView.swift
//  takenlijst
//
//  Created by Sydney Cairo on 13/10/2025.
//

import SwiftUI
import Combine
import Foundation

// MARK: - Model
struct TodoItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var isDone: Bool = false
}

// MARK: - ViewModel
final class TaskViewModel: ObservableObject {
    @Published var tasks: [TodoItem] = []
    @Published var newTitle: String = ""

    private let storageKey = "tasks.v1"

    init() { restore() }

    func add() {
        let t = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        tasks.append(TodoItem(title: t))
        newTitle = ""
        persist()
    }

    func toggle(_ task: TodoItem) {
        if let i = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[i].isDone.toggle()
            persist()
        }
    }

    func delete(at offsets: IndexSet) {
        tasks.remove(atOffsets: offsets)
        persist()
    }

    func clearCompleted() {
        tasks.removeAll { $0.isDone }
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func restore() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) else { return }
        tasks = decoded
    }
}

struct ContentView: View {
    @StateObject private var vm = TaskViewModel()
    @AppStorage("appearance") private var appearance: String = "system"
    @Environment(\.colorScheme) private var scheme

    private let lightBG = Color(red: 0.98, green: 0.92, blue: 0.88)
    private let darkBG  = Color(red: 0.07, green: 0.07, blue: 0.07)
    private let accent  = Color(red: 0.84, green: 0.24, blue: 0.20)

    // MARK: - Computed scheme
    private var currentScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            (currentScheme == .dark ? darkBG : lightBG)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // Header
                HStack {
                    Text("Takenlijstje")
                        .font(.title3.weight(.semibold))
                    Spacer()
                    Menu {
                        Picker("Thema", selection: $appearance) {
                            Label("Automatisch", systemImage: "circle.lefthalf.filled")
                                .tag("system")
                            Label("Donker", systemImage: "moon.fill")
                                .tag("dark")
                            Label("Licht", systemImage: "sun.max.fill")
                                .tag("light")
                        }
                    } label: {
                        Image(systemName: "paintbrush")
                            .imageScale(.large)
                            .padding(.trailing, 4)
                    }
                }
                .padding(.top, 20)
                .padding(.horizontal)
                .padding(.bottom, 8)

                // Takenlijst
                List {
                    ForEach(vm.tasks) { task in
                        HStack(spacing: 12) {
                            Button { vm.toggle(task) } label: {
                                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                                    .imageScale(.large)
                                    .foregroundStyle(task.isDone ? accent : .primary)
                            }
                            .buttonStyle(.plain)

                            Text(task.title)
                                .strikethrough(task.isDone, color: .secondary)
                                .foregroundStyle(task.isDone ? .secondary : .primary)
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete(perform: vm.delete)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)

                // Wis afgevinkte taken
                if vm.tasks.contains(where: { $0.isDone }) {
                    Button("Wis afgevinkte taken", role: .destructive, action: vm.clearCompleted)
                        .font(.footnote)
                        .tint(accent)
                        .padding(.bottom, 6)
                }

                // Nieuwe taak invoeren
                HStack(spacing: 10) {
                    TextField("Nieuwe taak...", text: $vm.newTitle)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.done)
                        .onSubmit(vm.add)

                    Button(action: vm.add) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 28))
                    }
                    .tint(accent)
                }
                .padding(.horizontal)
                .padding(.bottom, 90)
            }

            // + Knop rechtsonder
            Button(action: vm.add) {
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(18)
                    .background(Circle().fill(accent))
                    .shadow(radius: 4)
            }
            .padding(16)
        }
        .preferredColorScheme(currentScheme)
    }
}

// MARK: - App
@main
struct TakenlijstjeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

#Preview {
    ContentView()
}
