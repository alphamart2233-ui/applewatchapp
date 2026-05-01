import SwiftUI

struct ContentView: View {
    @StateObject private var monitor = PostureMonitor()
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    postureIndicator
                    statusText
                    deviationBar
                    actionButtons
                }
                .padding(.horizontal, 8)
            }
            .navigationTitle("Postura")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(monitor: monitor)
            }
        }
    }

    private var postureIndicator: some View {
        ZStack {
            Circle()
                .fill(indicatorColor.opacity(0.2))
                .frame(width: 90, height: 90)

            Circle()
                .stroke(indicatorColor, lineWidth: 4)
                .frame(width: 90, height: 90)

            Image(systemName: indicatorIcon)
                .font(.system(size: 38))
                .foregroundColor(indicatorColor)
        }
        .animation(.easeInOut(duration: 0.4), value: monitor.postureState)
    }

    private var statusText: some View {
        VStack(spacing: 2) {
            Text(statusTitle)
                .font(.headline)
                .foregroundColor(indicatorColor)

            Text(statusSubtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var deviationBar: some View {
        Group {
            if monitor.isCalibrated && monitor.isMonitoring {
                VStack(spacing: 3) {
                    HStack {
                        Text("Desviación")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(String(format: "%.0f°", monitor.deviationAngle))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 3)
                                .fill(barColor)
                                .frame(
                                    width: min(geo.size.width * monitor.deviationAngle / 45.0, geo.size.width),
                                    height: 6
                                )
                                .animation(.easeInOut(duration: 0.3), value: monitor.deviationAngle)
                        }
                    }
                    .frame(height: 6)

                    if monitor.postureState == .bad {
                        Text(String(format: "Mala postura: %.0fs", monitor.badPostureDuration))
                            .font(.caption2)
                            .foregroundColor(.red)
                    }
                }
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 6) {
            if !monitor.isCalibrated {
                Button(action: { monitor.calibrate() }) {
                    Label("Calibrar", systemImage: "person.fill.checkmark")
                        .font(.footnote)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
            } else if monitor.isMonitoring {
                Button(action: { monitor.stopMonitoring() }) {
                    Label("Pausar", systemImage: "pause.fill")
                        .font(.footnote)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                Button(action: { monitor.calibrate() }) {
                    Label("Recalibrar", systemImage: "arrow.clockwise")
                        .font(.caption2)
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
            } else {
                Button(action: { monitor.startMonitoring() }) {
                    Label("Reanudar", systemImage: "play.fill")
                        .font(.footnote)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

                Button(action: { monitor.calibrate() }) {
                    Label("Recalibrar", systemImage: "arrow.clockwise")
                        .font(.caption2)
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
            }
        }
    }

    private var indicatorColor: Color {
        switch monitor.postureState {
        case .uncalibrated: return .gray
        case .monitoring, .good: return .green
        case .bad: return .red
        }
    }

    private var barColor: Color {
        let ratio = monitor.deviationAngle / monitor.sensitivityThreshold
        if ratio < 0.6 { return .green }
        if ratio < 1.0 { return .yellow }
        return .red
    }

    private var indicatorIcon: String {
        switch monitor.postureState {
        case .uncalibrated: return "person.fill.questionmark"
        case .monitoring, .good: return "checkmark"
        case .bad: return "exclamationmark.triangle.fill"
        }
    }

    private var statusTitle: String {
        switch monitor.postureState {
        case .uncalibrated: return "Sin calibrar"
        case .monitoring, .good: return "Buena postura"
        case .bad: return "Mala postura"
        }
    }

    private var statusSubtitle: String {
        switch monitor.postureState {
        case .uncalibrated: return "Siéntate derecho y presiona Calibrar"
        case .good: return "Sigue así"
        case .monitoring: return "Monitoreando..."
        case .bad: return "Corrije tu postura"
        }
    }
}

struct SettingsView: View {
    @ObservedObject var monitor: PostureMonitor
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Sensibilidad")
                    .font(.headline)

                Text("Umbral de desviación")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Slider(
                    value: $monitor.sensitivityThreshold,
                    in: 5...30,
                    step: 1
                )

                HStack {
                    Text("Alta")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(String(format: "%.0f°", monitor.sensitivityThreshold))
                        .font(.caption)
                        .foregroundColor(.primary)
                    Spacer()
                    Text("Baja")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Divider()

                Text("Umbral bajo = más sensible a cambios pequeños")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Button("Listo") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .navigationTitle("Ajustes")
    }
}

#Preview {
    ContentView()
}
