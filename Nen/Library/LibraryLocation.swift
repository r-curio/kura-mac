import Foundation

extension LibraryStore {
    /// The library in use. Everything that reads or saves asks here, so a debug library can never
    /// be shown while saves go to the real one.
    ///
    /// Debug builds can point it elsewhere with `-NenLibraryPath <folder>`, or use a throwaway
    /// library of made-up items with `-NenFixtureItems <count>`. A count of 0 starts empty.
    static func currentRootURL(defaults: UserDefaults = .standard) throws -> URL {
        #if DEBUG
        if let path = defaults.string(forKey: "NenLibraryPath") {
            return URL(filePath: path, directoryHint: .isDirectory)
        }
        if let count = fixtureCount(defaults: defaults) {
            return FileManager.default.temporaryDirectory
                .appending(path: "NenFixtures-\(count)", directoryHint: .isDirectory)
        }
        #endif
        return try defaultRootURL()
    }

    static func isShowingDefault(defaults: UserDefaults = .standard) -> Bool {
        (try? currentRootURL(defaults: defaults) == defaultRootURL()) == true
    }

    #if DEBUG
    /// How many made-up items to show, or `nil` when not using any.
    static func fixtureCount(defaults: UserDefaults = .standard) -> Int? {
        guard defaults.string(forKey: "NenLibraryPath") == nil, defaults.object(forKey: "NenFixtureItems") != nil else { return nil }
        return max(0, defaults.integer(forKey: "NenFixtureItems"))
    }
    #endif
}
