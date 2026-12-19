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
            name: "TNT Saya All 99",
            price: "PHP 99",
            details: "Open Access Data + Unli FB/TikTok/Mobile Legends + Unli Calls & Texts (7 Days)",
            keyword: "SAYA99",
            recipient: "4545"
        ),
        TNTPromo(
            name: "TNT Surfsaya 30",
            price: "PHP 30",
            details: "Open Access Data + Unli FB/TikTok + Unli Calls/Texts (3 Days)",
            keyword: "SURFSAYA30",
            recipient: "4545"
        ),
        TNTPromo(
            name: "TNT Facebook 10",
            price: "PHP 10",
            details: "Facebook access for 1 day",
            keyword: "FB10",
            recipient: "4545"
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Free TNT Tools (Works Offline)") {
                    Button {
                        // Opens Phone app ready to dial *123# for free balance & Magic Data menu
                        if let encoded = "*123#".addingPercentEncoding(withAllowedCharacters: .urlHostAllowed),
                           let url = URL(string: "tel://\(encoded)") {
                            openURL(url)
                        }
                    } label: {
                        Label("Dial *123# (Check Balance & Magic Data)", systemImage: "phone.fill")
                    }

                    Button {
                        if let url = URL(string: "https://smart.com.ph") {
                            openURL(url)
                        }
                    } label: {
                        Label("Open Smart Portal (GigaPoints & Promos)", systemImage: "antenna.radiowaves.left.and.right")
                    }
                }

                Section("Register TNT Promo via SMS (4545)") {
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
