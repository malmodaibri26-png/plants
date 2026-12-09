import SwiftUI
import Combine

struct ContentView: View {

    @StateObject private var store = PlantStore()
    @AppStorage("hasStarted") private var hasStarted = false
    @State private var showAdd = false
    @State private var editingPlant: Plant?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {

        Group {
            if store.isEmpty && !hasStarted {
                StartJourneyView { showAdd = true }
            } else {
                plantsScreen
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.objectWillChange.send() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            store.objectWillChange.send()
        }
        .fullScreenCover(isPresented: $showAdd) {
            DesignSheet {
                SetReminderView { plant in
                    store.add(plant)
                    hasStarted = true
                }
            }
        }
        .fullScreenCover(item: $editingPlant) { plant in
            DesignSheet {
                SetReminderView(
                    plant: plant,
                    onSave: { store.update($0) },
                    onDelete: { store.delete(plant) }
                )
            }
        }
        
    }

    private var plantsScreen: some View {

        ZStack(alignment: .bottomTrailing) {

            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {

                Text("My Plants 🌱")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.white)
                    .padding(.horizontal)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                Divider().overlay(Color.white.opacity(0.15))

                if store.isEmpty {

                    Spacer()

                    Text("No reminders set yet..")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.gray)
                        .frame(maxWidth: .infinity)

                    Spacer()

                } else if store.allDone {

                    AllDoneView()

                } else {

                    TodayProgressView(done: store.doneCount, total: store.total)

                    List {

                        ForEach(store.sortedIDs, id: \.self) { id in
                            if let index = store.plants.firstIndex(where: { $0.id == id }) {
                                let plant = store.plants[index]

                                PlantRow(plant: $store.plants[index])
                                    .listRowBackground(Color.black)
                                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 0, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .contentShape(Rectangle())
                                    .onTapGesture { editingPlant = plant }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            withAnimation { store.delete(plant) }
                                        } label: {
                                            Image(systemName: "trash")
                                        }
                                        .tint(.red)
                                    }
                            }
                        }
                        .animation(.easeInOut, value: store.sortedIDs)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .animation(.easeInOut, value: store.allDone)

            AddButton { showAdd = true }
                .padding(.trailing, 30)
                .padding(.bottom, 8)
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
