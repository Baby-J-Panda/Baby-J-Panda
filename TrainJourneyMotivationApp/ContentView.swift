import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var manager: JourneyManager
    @State private var newStopName = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                MovingWindowView(londonMode: manager.hasLondonApproach)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)

                if let banner = manager.bannerMessage {
                    Text(banner)
                        .font(.subheadline.weight(.semibold))
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.yellow.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                }

                HStack {
                    TextField("Add task stop (e.g. Write proposal)", text: $newStopName)
                        .textFieldStyle(.roundedBorder)
                    Button("Add") {
                        manager.addStop(named: newStopName)
                        newStopName = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)

                List {
                    ForEach(Array(manager.stops.enumerated()), id: \.element.id) { index, stop in
                        HStack {
                            Text(index == manager.currentStopIndex && manager.isRunning ? "🚉" : "•")
                            Text(stop.name)
                            Spacer()
                            if manager.isRunning && index == manager.currentStopIndex {
                                Text("Current")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: manager.removeStops)
                }
                .listStyle(.plain)

                VStack(spacing: 6) {
                    Text("Current segment: \(format(seconds: manager.secondsRemainingInCurrentLeg))")
                    Text("Total remaining: \(format(seconds: manager.totalSecondsRemaining))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Button(manager.isRunning ? "Stop Journey" : "Start Journey") {
                        manager.isRunning ? manager.stopJourney() : manager.startJourney()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(manager.isRunning ? .red : .blue)
                    .disabled(manager.stops.isEmpty && !manager.isRunning)
                }
                .padding(.bottom)
            }
            .navigationTitle("Focus Train Journey")
        }
    }

    private func format(seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

#Preview {
    ContentView()
        .environmentObject(JourneyManager())
}
