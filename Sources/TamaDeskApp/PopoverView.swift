import SwiftUI
import TamaDeskCore

struct PopoverView: View {
    @ObservedObject var viewModel: PopoverViewModel

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(phaseEmoji)
                    .font(.system(size: 28))
                VStack(alignment: .leading) {
                    Text("TamaDesk")
                        .font(.headline)
                    Text(phaseLabel)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if let form = viewModel.petState.adultForm {
                    Text(formLabel(form))
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.2))
                        .cornerRadius(8)
                }
            }

            Divider()

            VStack(spacing: 10) {
                StatBar(label: "Hambre", value: viewModel.petState.hunger, color: .red, emoji: "❤️")
                StatBar(label: "Felicidad", value: viewModel.petState.happiness, color: .yellow, emoji: "😊")
                StatBar(label: "Energía", value: viewModel.petState.energy, color: .blue, emoji: "⚡")
                StatBar(label: "Curiosidad", value: viewModel.petState.curiosity, color: .purple, emoji: "🧠")
            }

            Divider()

            HStack(spacing: 12) {
                Button(action: viewModel.feed) {
                    VStack {
                        Text("🍙").font(.title2)
                        Text("Alimentar").font(.caption2)
                    }
                }
                .buttonStyle(.plain)

                Button(action: viewModel.play) {
                    VStack {
                        Text("🎮").font(.title2)
                        Text("Jugar").font(.caption2)
                    }
                }
                .buttonStyle(.plain)
            }

            Divider()

            HStack {
                Text("Pomodoros: \(viewModel.petState.pomodorosCompleted)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("Día \(viewModel.petState.dayCount)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Button("Salir") {
                viewModel.quit()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 260)
    }

    private var phaseEmoji: String {
        switch viewModel.petState.phase {
        case .egg: return "🥚"
        case .baby: return "🐣"
        case .juvenile: return "🐱"
        case .adult: return "🦊"
        }
    }

    private var phaseLabel: String {
        switch viewModel.petState.phase {
        case .egg: return "Huevo"
        case .baby: return "Bebé — Día \(viewModel.petState.dayCount)"
        case .juvenile: return "Juvenil — Día \(viewModel.petState.dayCount)"
        case .adult: return "Adulto"
        }
    }

    private func formLabel(_ form: AdultForm) -> String {
        switch form {
        case .kitsune: return "🦊 Kitsune"
        case .tanuki: return "🐼 Tanuki"
        case .fukurou: return "🦉 Fukurou"
        case .ryuu: return "🐉 Ryuu"
        }
    }
}

struct StatBar: View {
    let label: String
    let value: Double
    let color: Color
    let emoji: String

    var body: some View {
        HStack(spacing: 8) {
            Text(emoji).font(.caption)
            Text(label)
                .font(.caption)
                .frame(width: 65, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.7))
                        .frame(width: geo.size.width * CGFloat(value / 100))
                }
            }
            .frame(height: 8)
            Text("\(Int(value))")
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(width: 28, alignment: .trailing)
        }
    }
}

class PopoverViewModel: ObservableObject {
    @Published var petState: PetState = PetState()

    var onFeed: (() -> Void)?
    var onPlay: (() -> Void)?

    func feed() { onFeed?() }
    func play() { onPlay?() }
    func quit() { NSApp.terminate(nil) }
}
