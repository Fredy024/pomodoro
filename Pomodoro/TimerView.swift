import SwiftUI

struct TimerView: View {
    @ObservedObject var model: TimerModel

    private let focusColor = Color(red: 0.85, green: 0.28, blue: 0.20)
    private let shortBreakColor = Color(red: 0.22, green: 0.60, blue: 0.28)
    private let longBreakColor = Color(red: 0.18, green: 0.45, blue: 0.75)

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(lineWidth: 8)
                    .opacity(0.10)
                    .foregroundColor(.black)

                Circle()
                    .trim(from: 0, to: progressForDisplay)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [modeColor, modeColor.opacity(0.6)]),
                            center: .center,
                            startAngle: .degrees(-90),
                            endAngle: .degrees(270)
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: model.progress)

                Circle()
                    .trim(from: progressForDisplay - 0.002, to: progressForDisplay)
                    .stroke(
                        modeColor,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: model.progress)
                    .shadow(color: modeColor.opacity(0.4), radius: 4)

                VStack(spacing: 2) {
                    Text(timeString(from: model.timeRemaining))
                        .font(.system(size: 52, weight: .thin, design: .monospaced))
                        .foregroundColor(Color(hex: "2C2C2C"))

                    HStack(spacing: 6) {
                        Circle()
                            .fill(modeColor)
                            .frame(width: 6, height: 6)

                        Text(model.modeLabel.uppercased())
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(modeColor.opacity(0.85))
                            .tracking(2)
                    }
                    .padding(.top, 2)

                    Text("\(model.completedSessions) sessions completed")
                        .font(.system(size: 10, weight: .light))
                        .foregroundColor(Color(hex: "999999"))
                        .padding(.top, 6)
                }
            }
            .frame(width: 210, height: 210)
        }
    }

    private var progressForDisplay: CGFloat {
        if model.timerState == .idle { return 1.0 }
        return model.progress
    }

    private var modeColor: Color {
        switch model.timerMode {
        case .focus: return focusColor
        case .shortBreak: return shortBreakColor
        case .longBreak: return longBreakColor
        }
    }

    private func timeString(from seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
