import AppIntents
import SwiftUI
// MARK: - Edit Widget faces
struct WidgetFace: AppEntity {
    var id: String
    //var name: String
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = ""
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(id)")
    }
    
    static var defaultQuery = WidgetTypeQuery()
    
    static var allFaces: [WidgetFace] {
        //print("Fetching allFaces...")
        let types = loadUserDefaults().map {
            WidgetFace(id: $0)
        }
        //print("allFaces: \(types)")
        return types
    }
    
    static func loadUserDefaults() -> [String] {
        //print("Loading UserDefaults...")
        let items = fetchUserDefaults().items ?? ["Choose"]
        //print("Loaded items from UserDefaults: \(items)")
        return items
    }
}
// MARK: - Get data from selectedWidgetViewList in userdefault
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
    func entities(for identifiers: [WidgetFace.ID]) async throws -> [WidgetFace] {
        WidgetFace.allFaces.filter {
            identifiers.contains($0.id)
        }
    }
    
    func suggestedEntities() async throws -> [WidgetFace] {
        WidgetFace.allFaces
    }
    
    func defaultResult() async -> WidgetFace? {
        WidgetFace(id: "Choose")
    }
}

struct WidgetFaceIntent: AppIntent, WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Widget Type"
    static var description: IntentDescription = IntentDescription("Select Widget Type")
    
    @Parameter(title: "Current Widget")
    var WidgetFace: WidgetFace
}
