import Foundation

@main
enum PhraseTakesSmoke {
    static func main() throws {
        let scratch = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: scratch) }
        AudioFileManager.recordingsDirectoryOverride = scratch

        let id = UUID()
        let takeOnlyID = UUID()
        let defaultAudio = Data([1, 2, 3])
        _ = try AudioFileManager.saveRecordingData(defaultAudio, fileName: "default.m4a")
        let phrases = [id, takeOnlyID].map {
            Phrase(id: $0, label: "Hello", text: "Hello", symbolRaw: "custom", tintRaw: "lime",
                   audioFileName: $0 == id ? "default.m4a" : nil)
        }
        precondition(PhraseMood.allCases.map(\.rawValue) == ["happy", "annoyed", "calm", "urgent"])
        var fileNames: [PhraseMood: String] = [:]
        var takeAudio: [PhraseMood: Data] = [:]
        for (index, mood) in PhraseMood.allCases.enumerated() {
            let audio = Data([UInt8(index), 5, 6])
            let name = mood.rawValue + ".m4a"
            _ = try AudioFileManager.saveRecordingData(audio, fileName: name)
            fileNames[mood] = name
            takeAudio[mood] = audio
        }
        let url = AudioFileManager.createExportPackage(
            phrases: phrases, takeFileNames: [id: fileNames, takeOnlyID: [.calm: "calm.m4a", .urgent: "missing.m4a"]]
        )!
        let package = try AudioFileManager.readExportPackage(at: url)
        precondition(package.version == 1 && package.messages.count == 1 && package.phrases.count == 2)
        precondition(Data(base64Encoded: package.messages[0].data) == defaultAudio)
        let takes = package.takes ?? []
        precondition(takes.count == 5)
        precondition(takes.filter { $0.id == takeOnlyID.uuidString }.map(\.moodRaw) == ["calm"])
        for take in takes {
            let mood = PhraseMood(rawValue: take.moodRaw)!
            let first = AudioFileManager.storeImportedAudio(take.message)!
            let second = AudioFileManager.storeImportedAudio(take.message)!
            precondition(first != second)
            let expected = takeAudio[mood]
            let imported = try Data(contentsOf: AudioFileManager.getURL(for: first))
            precondition(imported == expected)
            precondition(AudioFileManager.setAsidePendingDelete(fileName: first))
            precondition(!AudioFileManager.exists(fileName: first))
            precondition(AudioFileManager.restorePendingDelete(fileName: first))
            precondition(AudioFileManager.exists(fileName: first))
            precondition(AudioFileManager.setAsidePendingDelete(fileName: first))
            precondition(AudioFileManager.setAsidePendingDelete(fileName: second))
            AudioFileManager.purgePendingDeletes(preserving: [second])
            precondition(!AudioFileManager.restorePendingDelete(fileName: first))
            precondition(AudioFileManager.exists(fileName: second))
        }

        let legacy = Data(#"{"version":1,"exported_at":"","messages":[],"phrases":[]}"#.utf8)
        let legacyPackage = try JSONDecoder().decode(AudioFileManager.ExportPackage.self, from: legacy)
        precondition(legacyPackage.takes == nil)
        print("Phrase take export, import, and audio undo smoke tests passed")
    }
}
