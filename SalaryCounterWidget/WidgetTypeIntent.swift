import AppIntents
import SwiftUI

struct WidgetType: AppEntity {
    var id: String
    var name: String
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = ""
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(id)")
    }
    
    static var defaultQuery = WidgetTypeQuery()
    
    static var allTypes: [WidgetType] {
        //print("Fetching allTypes...")
        let types = loadUserDefaults().map {
            WidgetType(id: $0, name: $0)
        }
        //print("allTypes: \(types)")
        return types
    }
    
    static func loadUserDefaults() -> [String] {
        //print("Loading UserDefaults...")
        let items = fetchUserDefaults().items ?? ["Choose"]
        //print("Loaded items from UserDefaults: \(items)")
        return items
    }
}

class fetchUserDefaults {
    var items: [String]? {
        didSet {
            //print("UserDefaults items updated to: \(items ?? ["nil"])")
            NotificationCenter.default.post(name: .userDefaultsChanged, object: nil)
        }
    }
    
    init() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        items = sharedDefaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? [""]
        //print("Initial items: \(items ?? ["nil"])")
        
        NotificationCenter.default.addObserver(self, selector: #selector(userDefaultsDidChange), name: UserDefaults.didChangeNotification, object: nil)
    }
    
    @objc private func userDefaultsDidChange() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        items = sharedDefaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? [""]
        //print("UserDefaults changed, new items: \(items ?? ["nil"])")
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: UserDefaults.didChangeNotification, object: nil)
    }
}

extension Notification.Name {
    static let userDefaultsChanged = Notification.Name("userDefaultsChanged")
}

struct WidgetTypeQuery: EntityQuery {
    func entities(for identifiers: [WidgetType.ID]) async throws -> [WidgetType] {
        WidgetType.allTypes.filter {
            identifiers.contains($0.id)
        }
    }
    
    func suggestedEntities() async throws -> [WidgetType] {
        WidgetType.allTypes
    }
    
    func defaultResult() async -> WidgetType? {
        WidgetType(id: "Choose", name: "Choose")
    }
}

struct WidgetTypeIntent: AppIntent, WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Widget Type"
    static var description: IntentDescription = IntentDescription("Select Widget Type")
    
    @Parameter(title: "Current Widget")
    var widgetType: WidgetType
}
