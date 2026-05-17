import SwiftUI

struct WorkoutTimerView: View {
    @StateObject private var model = WorkoutTimerModel()

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                timerPane
                    .frame(width: proxy.size.width * 0.54)

                counterPane
                    .frame(width: proxy.size.width * 0.46)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.workoutBackground)
            .foregroundStyle(.white)
        }
        .ignoresSafeArea()
        .statusBarHidden()
    }

    private var timerPane: some View {
        ZStack {
            Color.timerPane

            VStack(spacing: 20) {
                timeControls

                Spacer(minLength: 0)

                Text(model.remainingTimeText)
                    .font(.system(size: 116, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.4)
                    .monospacedDigit()
                    .lineLimit(1)
                    .accessibilityLabel("Timer \(model.remainingTimeText)")

                Text(model.timerStatusText)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .textCase(.uppercase)
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.72))

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 24)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            model.toggleTimer()
        }
        .onLongPressGesture(minimumDuration: 0.65) {
            model.resetTimer()
        }
    }

    private var counterPane: some View {
        ZStack {
            Color.counterPane

            VStack(spacing: 18) {
                Text("ROUNDS + REPS")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.72))

                Spacer(minLength: 0)

                Text("\(model.count)")
                    .font(.system(size: 184, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.35)
                    .monospacedDigit()
                    .lineLimit(1)
                    .accessibilityLabel("Counter \(model.count)")

                Text("TAP TO ADD")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .textCase(.uppercase)
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.72))

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 28)
        }
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(.white.opacity(0.12))
                .frame(width: 2)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            model.incrementCount()
        }
        .onLongPressGesture(minimumDuration: 0.65) {
            model.resetCount()
        }
    }

    private var timeControls: some View {
        HStack(spacing: 12) {
            ForEach(model.presets, id: \.self) { minutes in
                Button {
                    model.setDuration(minutes: minutes)
                } label: {
                    Text("\(minutes)")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .frame(width: 46, height: 38)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(model.durationMinutes == minutes ? Color.white : Color.white.opacity(0.14))
                        )
                        .foregroundStyle(model.durationMinutes == minutes ? Color.timerPane : Color.white)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(minutes) minute AMRAP")
            }

            Stepper {
                Text("\(model.durationMinutes) MIN")
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .frame(minWidth: 74)
            } onIncrement: {
                model.adjustDuration(by: 1)
            } onDecrement: {
                model.adjustDuration(by: -1)
            }
            .tint(.white)
            .foregroundStyle(.white)
            .padding(.leading, 4)
        }
        .allowsHitTesting(!model.isRunning)
        .opacity(model.isRunning ? 0.38 : 1)
    }
}

private extension Color {
    static let workoutBackground = Color(red: 0.04, green: 0.045, blue: 0.05)
    static let timerPane = Color(red: 0.03, green: 0.28, blue: 0.33)
    static let counterPane = Color(red: 0.55, green: 0.07, blue: 0.10)
}
