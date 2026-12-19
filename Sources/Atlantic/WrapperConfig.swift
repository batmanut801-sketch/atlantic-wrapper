import Foundation

struct UserscriptItem {
    let name: String
    let atStart: Bool
    /// Base name of a .js file in the app bundle, without the extension.
    let file: String
}

enum WrapperConfig {
    static let appName = "Atlantic"
    static let startURL = "https://atlantic.bz"
    static let userscripts: [UserscriptItem] = [
    UserscriptItem(name: "Universal Video Downloader", atStart: true, file: "userscript-0")
    ]
    static let blockRedirects = true
    /// Files in the app bundle holding the adblock rules, one JSON list each.
    static let ruleLists: [String] = ["rules-0"]
}
