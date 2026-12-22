// macOS app target: MovieCon Reciever (macOS 15)
import SwiftUI
import AppKit
import Combine
import MultipeerConnectivity

@main
struct MovieConRecieverApp: App {
    var body: some Scene {
        Window("MovieCon Reciever", id: "main") { RecieverView() }
    }
}

final class BookingReciever: NSObject, ObservableObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate {
    @Published var bookings: [String] = UserDefaults.standard.stringArray(forKey: "bookings") ?? [] {
        didSet { UserDefaults.standard.set(bookings, forKey: "bookings") }
    }
    @Published var status = "Waiting for an iPhone"

    private let peer = MCPeerID(displayName: "MovieCon Reciever")
    private lazy var session = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
    private lazy var advertiser = MCNearbyServiceAdvertiser(peer: peer, discoveryInfo: nil, serviceType: "moviecon")

    override init() {
        super.init()
        session.delegate = self
        advertiser.delegate = self
        advertiser.startAdvertisingPeer()
    }

    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        DispatchQueue.main.async { self.status = "Could not start: \(error.localizedDescription)" }
    }

    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            let count = session.connectedPeers.count
            self.status = count == 0 ? "Waiting for an iPhone" : "Connected devices: \(count)"
        }
    }
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard let message = String(data: data, encoding: .utf8) else { return }
        DispatchQueue.main.async {
            self.bookings.insert(message, at: 0)
            NSSound.beep()
        }
    }
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

struct RecieverView: View {
    @StateObject private var reciever = BookingReciever()

    var body: some View {
        Group {
            if reciever.bookings.isEmpty {
                ContentUnavailableView("No bookings yet", systemImage: "film",
                    description: Text("Book a session in MovieCon on your iPhone."))
            } else {
                List(Array(reciever.bookings.enumerated()), id: \.offset) { _, booking in
                    Text(booking)
                        .font(.system(.title3, design: .serif))
                        .textSelection(.enabled)
                        .padding(.vertical, 6)
                }
            }
        }
        .frame(minWidth: 520, minHeight: 320)
        .navigationSubtitle(reciever.status)
        .toolbar {
            Button("Clear bookings") { reciever.bookings = [] }
                .disabled(reciever.bookings.isEmpty)
        }
    }
}
