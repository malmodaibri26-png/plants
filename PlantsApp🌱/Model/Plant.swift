import Foundation

struct Plant: Identifiable, Codable {
    var id = UUID()
    var name: String
    var room: String
    var light: String = "Full Sun"
    var water: String = "20-50 ml"
    var wateringDays: String = "Every day"
    var lastWateredDate: Date? = nil

    var isDone: Bool {
        get {
            guard let date = lastWateredDate else { return false }
            return Calendar.current.isDateInToday(date)
        }
        set {
            lastWateredDate = newValue ? Date() : nil
        }
    }

}

