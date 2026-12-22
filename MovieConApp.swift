// iOS app target: MovieCon (iOS 17+)
import SwiftUI
import Combine
import MultipeerConnectivity
import UIKit

@main
struct MovieConApp: App {
    var body: some Scene {
        WindowGroup { BookingView() }
    }
}

// Finds the Mac receiver and sends bookings
final class BookingSender: NSObject, ObservableObject, MCSessionDelegate, MCNearbyServiceBrowserDelegate {
    @Published var isConnected = false

    private let peer = MCPeerID(displayName: UIDevice.current.name)
    private lazy var session = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
    private lazy var browser = MCNearbyServiceBrowser(peer: peer, serviceType: "moviecon")

    override init() {
        super.init()
        session.delegate = self
        browser.delegate = self
        browser.startBrowsingForPeers()
    }

    func restart() {
        guard session.connectedPeers.isEmpty else { return }
        browser.stopBrowsingForPeers()
        browser.startBrowsingForPeers()
    }

    func send(_ message: String) -> Bool {
        guard !session.connectedPeers.isEmpty else { return false }
        do {
            try session.send(Data(message.utf8), toPeers: session.connectedPeers, with: .reliable)
            return true
        } catch {
            return false
        }
    }

    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 15)
    }
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}

    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            self.isConnected = !session.connectedPeers.isEmpty
            if state == .notConnected { self.restart() }
        }
    }
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}
