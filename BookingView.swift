// iOS app target: booking screen
import SwiftUI

struct BookingView: View {
    @StateObject private var sender = BookingSender()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("name") private var name = ""
    @State private var movie = "The Last Projectionist"
    @State private var date = Date()
    @State private var time = "7:30 PM"
    @State private var result = ""
    @State private var showResult = false

    // Sample lineup: replace with your own movies and session times
    private let movies = ["The Last Projectionist", "Orbit of Glass", "Midnight Matinee", "Paper Comets"]
    private let times = ["11:00 AM", "1:45 PM", "4:30 PM", "7:30 PM", "10:15 PM"]

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Your name") {
                    TextField("Name", text: $name).textContentType(.name)
                }
                Section("Session") {
                    Picker("Movie", selection: $movie) {
                        ForEach(movies, id: \.self) { Text($0) }
                    }
                    DatePicker("Date", selection: $date, in: Calendar.current.startOfDay(for: .now)..., displayedComponents: .date)
                    Picker("Time", selection: $time) {
                        ForEach(times, id: \.self) { Text($0) }
                    }
                }
                Section {
                    Button("Book session", action: book)
                        .frame(maxWidth: .infinity)
                        .disabled(trimmedName.isEmpty || !sender.isConnected)
                } footer: {
                    Text(sender.isConnected ? "Connected to MovieCon Reciever."
                         : "Looking for the Mac. Open MovieCon Reciever on the same Wi-Fi.")
                }
            }
            .navigationTitle("MovieCon")
            .fontDesign(.serif)
            .tint(.purple)
            .alert(result, isPresented: $showResult) { Button("OK") {} }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { sender.restart() }
            }
        }
    }

    private func book() {
        let day = date.formatted(date: .long, time: .omitted)
        let message = "\(trimmedName) Booked a MovieCon session for \(movie) on \(day) at \(time)."
        result = sender.send(message) ? "Session booked" : "Booking not sent. Check the Mac and try again."
        showResult = true
    }
}
