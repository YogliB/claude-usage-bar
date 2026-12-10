import SwiftUI

struct SpendLimit: Equatable {
    let spent: String
    let limit: String
    let percent: Int
    let resets: String
}

func parseSpendLimit(_ output: String) -> SpendLimit? {
    let pattern = #/Spend limit: \$([\d,.]+) / \$([\d,.]+) spent this month \((\d+)%\) · resets (.+)/#
    guard let match = output.firstMatch(of: pattern), let percent = Int(match.3) else { return nil }
    return SpendLimit(spent: String(match.1), limit: String(match.2), percent: percent, resets: String(match.4).trimmingCharacters(in: .whitespaces))
}

func runUsageCommand() -> String {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/zsh")
    process.arguments = ["-lc", "cd /tmp && claude -p /usage"]
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = Pipe()
    do { try process.run() } catch { return "" }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return String(decoding: data, as: UTF8.self)
}

@MainActor
final class UsageModel: ObservableObject {
    @Published var spendLimit: SpendLimit?
    @Published var error: String?
    @Published var updatedAt: Date?
    private var timer: Timer?

    init() {
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { _ in
            Task { @MainActor in self.refresh() }
        }
    }

    func refresh() {
        Task.detached {
            let output = runUsageCommand()
            let parsed = parseSpendLimit(output)
            await MainActor.run {
                self.spendLimit = parsed
                self.error = parsed == nil ? (output.isEmpty ? "claude -p /usage returned nothing" : "No spend limit in /usage output") : nil
                self.updatedAt = Date()
            }
        }
    }
}

struct UsageView: View {
    @ObservedObject var model: UsageModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Spend limit").font(.headline)
            if let spend = model.spendLimit {
                HStack {
                    ProgressView(value: Double(min(spend.percent, 100)), total: 100)
                        .tint(spend.percent >= 90 ? .red : .accentColor)
                    Text("\(spend.percent)% used").monospacedDigit()
                }
                Text("$\(spend.spent) / $\(spend.limit) spent this month").monospacedDigit()
                Text("Resets \(spend.resets)").foregroundStyle(.secondary)
            } else {
                Text(model.error ?? "Loading…").foregroundStyle(.secondary)
            }
            if let updatedAt = model.updatedAt {
                Text("Updated \(updatedAt.formatted(date: .omitted, time: .shortened))").font(.caption).foregroundStyle(.tertiary)
            }
            Divider()
            HStack {
                Button("Refresh") { model.refresh() }
                Spacer()
                Button("Quit") { NSApplication.shared.terminate(nil) }
            }
        }
        .padding()
        .frame(width: 320)
    }
}

@main
struct ClaudeUsageBarApp: App {
    @StateObject private var model = UsageModel()

    init() {
        if CommandLine.arguments.contains("--self-test") {
            let sample = "Spend limit: $632.78 / $650.00 spent this month (97%) · resets Dec 1 at 2am (Asia/Jerusalem)\n"
            precondition(parseSpendLimit(sample) == SpendLimit(spent: "632.78", limit: "650.00", percent: 97, resets: "Dec 1 at 2am (Asia/Jerusalem)"))
            precondition(parseSpendLimit("Usage: 0 input") == nil)
            print("self-test ok")
            exit(0)
        }
    }

    var body: some Scene {
        MenuBarExtra {
            UsageView(model: model)
        } label: {
            Text(model.spendLimit.map { "✳ \($0.percent)%" } ?? "✳ –")
        }
        .menuBarExtraStyle(.window)
    }
}
