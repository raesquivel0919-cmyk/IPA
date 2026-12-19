import SwiftUI

struct DataPlan: Identifiable {
    let id = UUID()
    let name: String
    let price: String
    let code: String
}

@main
struct CellularConnectApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @Environment(\.openURL) private var openURL
    @State private var selectedPlan: DataPlan?
    @State private var generatedLPA: String = ""
    @State private var showReceipt = false

    let plans = [
        DataPlan(name: "1GB Starter Data (7 Days)", price: "PHP 99", code: "1GB"),
        DataPlan(name: "5GB Standard Data (15 Days)", price: "PHP 299", code: "5GB"),
        DataPlan(name: "15GB Heavy Data (30 Days)", price: "PHP 599", code: "15GB")
    ]

    var body: some View {
        NavigationStack {
            List(plans) { plan in
                VStack(alignment: .leading, spacing: 8) {
                    Text(plan.name)
                        .font(.headline)
                    Text(plan.price)
                        .font(.title2.bold())
                        .foregroundStyle(.blue)

                    Button("Pay & Connect") {
                        processCheckout(for: plan)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 4)
                }
                .padding(.vertical, 6)
            }
            .navigationTitle("Cellular Connect")
            .sheet(isPresented: $showReceipt) {
                if let plan = selectedPlan {
                    ReceiptView(plan: plan, lpaCode: generatedLPA) {
                        installESIM(lpa: generatedLPA)
                    }
                }
            }
        }
    }

    func processCheckout(for plan: DataPlan) {
        let token = "PAID-" + UUID().uuidString.prefix(8).uppercased()
        let smdp = "https://example-telecom.com"
        generatedLPA = "LPA:1$\(smdp)$\(token)"
        selectedPlan = plan
        showReceipt = true
    }

    func installESIM(lpa: String) {
        guard let encoded = lpa.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://apple.com") else {
            return
        }
        openURL(url)
    }
}

struct ReceiptView: View {
    let plan: DataPlan
    let lpaCode: String
    let onInstall: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 54))
                .foregroundStyle(.green)

            Text("Payment Verified (\(plan.price))")
                .font(.title3.bold())

            Text(plan.name)
                .foregroundStyle(.secondary)

            Button("Install Cellular Plan on iPhone") {
                onInstall()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            VStack(alignment: .leading, spacing: 4) {
                Text("Manual LPA Code:")
                    .font(.caption.bold())
                Text(lpaCode)
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(10)
        }
        .padding()
    }
}
