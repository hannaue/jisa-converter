import AppIntents
import Foundation

/// コントロールセンターのボタンなどから使う：コピーした文章を時差アプリで変換する。
/// ウィジェット拡張の中でも動くように、アプリの URL（jisa://paste）を開くだけにしている。
struct ConvertClipboardIntent: AppIntent {
    static let title: LocalizedStringResource = "コピーした時間を変換"
    static let description = IntentDescription("コピーしている文章から日時を読み取り、登録した場所の時刻に変換します。")

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "jisa://paste")!))
    }
}

/// 時差アプリをそのまま開く
struct OpenJisaIntent: AppIntent {
    static let title: LocalizedStringResource = "時差を開く"

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "jisa://open")!))
    }
}
