import SwiftUI

struct ContentView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var isRefreshing = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {
                    Spacer()

                    if healthKitManager.isAuthorized {
                        VStack(spacing: 16) {
                            Image(systemName: "figure.walk")
                                .font(.system(size: 60))
                                .foregroundStyle(.white)

                            Text("Today's Steps")
                                .font(.title2)
                                .fontWeight(.medium)
                                .foregroundStyle(.white.opacity(0.9))

                            Text("\(healthKitManager.stepCount)")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .contentTransition(.numericText())

                            if let lastUpdate = HealthKitManager.getLastUpdateFromAppGroup() {
                                Text("Updated \(lastUpdate.formatted(date: .omitted, time: .shortened))")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                        }
                        .padding(40)
                        .background {
                            RoundedRectangle(cornerRadius: 30)
                                .fill(.ultraThinMaterial)
                        }
                        .shadow(radius: 20)
                    } else if let error = healthKitManager.authorizationError {
                        ErrorView(error: error) {
                            Task {
                                await healthKitManager.requestAuthorization()
                            }
                        }
                    } else {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.5)
                    }

                    Spacer()

                    Button {
                        Task {
                            isRefreshing = true
                            await healthKitManager.fetchTodaySteps()
                            isRefreshing = false
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Refresh")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding()
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                        }
                    }
                    .disabled(isRefreshing)
                    .opacity(isRefreshing ? 0.6 : 1.0)
                    .padding(.bottom, 40)
                }
                .padding()
            }
            .navigationTitle("Step Counter")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ErrorView: View {
    let error: Error
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundStyle(.white)

            Text("Unable to Access Health Data")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.white)

            Text(error.localizedDescription)
                .font(.body)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)

            Button("Try Again") {
                retryAction()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(40)
        .background {
            RoundedRectangle(cornerRadius: 30)
                .fill(.ultraThinMaterial)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(HealthKitManager.shared)
}
