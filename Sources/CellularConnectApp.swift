import SwiftUI
import MessageUI

struct TNTPromo: Identifiable {
    let id = UUID()
    let name: String
    let price: String
    let details: String
    let keyword: String
    let recipient: String
}

@main
struct CellularConnectApp: App {
    var body: some Scene {
        WindowGroup {
            TNTConnectView()
        }
    }
}

struct TNTConnectView: View {
    @Environment(\.openURL) private var openURL
    @State private var activeSMSPromo: TNTPromo?
    @State private var showNoSMSAlert = false

    let promos = [
        TNTPromo(
            name: "TNT Magic Data 99",
            price: "PHP 99",
            details: "2GB No-Expiry Data for all sites",
            keyword: "MAGICDATA99",
            recipient: "9999"
        ),
        TNTPromo(
            name: "TNT Surfsaya 30",
            price: "PHP 30",
            details: "300MB Open Access + Unli FB/TikTok + Unli Calls/Texts (3 Days)",
            keyword: "SURFSAYA30",
            recipient: "4545"
        ),
        TNTPromo(
            name: "TNT Giga Video 50",
            price: "PHP 50",
            details: "1GB Open Access + 1GB/day Video Every Day (3 Days)",
            keyword: "GIGAVIDEO50",
            recipient: "9999"
        ),
        TNTPromo(
            name: "Check TNT Balance",
            price: "Free",
            details: "Check remaining load and active data promos",
            keyword: "BAL",
            recipient: "222"
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Quick Actions") {
                    Button {
                        if let url = URL(string: "https://smart.com.ph") {
                            openURL(url)
                        }
                    } label: {
                        Label("Open Smart App (Check GigaPoints / Freebies)", systemImage: "antenna.radiowaves.left.and.right")
                    }
                }

                Section("Register TNT Promo via SMS") {
                    ForEach(promos) { promo in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(promo.name)
                                    .font(.headline)
                                Spacer()
                                Text(promo.price)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.orange)
                            }

                            Text(promo.details)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Button("Prepare SMS (\(promo.keyword) → \(promo.recipient))") {
                                if MFMessageComposeViewController.canSendText() {
                                    activeSMSPromo = promo
                                } else {
                                    showNoSMSAlert = true
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                            .padding(.top, 4)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            .navigationTitle("TNT Data Connect")
            .sheet(item: $activeSMSPromo) { promo in
                SMSComposerView(recipient: promo.recipient, body: promo.keyword)
            }
            .alert("SMS Unavailable", isPresented: $showNoSMSAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("This device cannot send SMS messages right now.")
            }
        }
    }
}

struct SMSComposerView: UIViewControllerRepresentable {
    let recipient: String
    let body: String
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.recipients = [recipient]
        controller.body = body
        controller.messageComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(dismiss: dismiss)
    }

    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let dismiss: DismissAction
        init(dismiss: DismissAction) { self.dismiss = dismiss }

        func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
            dismiss()
        }
    }
}
