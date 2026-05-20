import SwiftUI

struct ContentView: View {
    @ObservedObject var model: TimerModel

    var body: some View {
        VStack(spacing: 18) {
            TimerView(model: model)

            Picker("Mode", selection: Binding(
                get: { model.timerMode },
                set: { model.switchMode(to: $0) }
            )) {
                ForEach(TimerMode.allCases, id: \.self) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 16)
            .disabled(model.timerState != .idle)
            .opacity(model.timerState == .idle ? 1.0 : 0.5)

            HStack(spacing: 20) {
                Button(action: { model.toggle() }) {
                    HStack(spacing: 6) {
                        Image(systemName: toggleIcon)
                            .font(.system(size: 12, weight: .bold))
                        Text(model.toggleButtonLabel)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(width: 110, height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(toggleButtonColor)
                    )
                }
                .buttonStyle(.plain)

                Button(action: { model.reset() }) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 12, weight: .medium))
                        Text("Reset")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(hex: "888888"))
                    .frame(width: 90, height: 34)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black.opacity(0.05))
                    )
                }
                .buttonStyle(.plain)
            }

            Spacer().frame(height: 4)
        }
        .frame(width: 280, height: 380)
        .padding(.top, 12)
    }

    private var toggleIcon: String {
        switch model.timerState {
        case .idle: return "play.fill"
        case .running: return "pause.fill"
        case .paused: return "play.fill"
        }
    }

    private var toggleButtonColor: Color {
        switch model.timerState {
        case .idle:
            return Color(red: 0.85, green: 0.28, blue: 0.20)
        case .running:
            return Color.orange
        case .paused:
            return Color(red: 0.85, green: 0.28, blue: 0.20)
        }
    }
}
