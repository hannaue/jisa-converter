import AppIntents
import Foundation

/// アプリ本体とつなぐための入り口。アプリの起動時に中身を入れる（コントロールの拡張機能の中では空のまま）
@MainActor
enum JisaBridge {
    static var onPaste: (() -> Void)?
}

/// コントロールセンターのボタンなどから使う：コピーした文章を時差アプリで変換する。
/// openAppWhenRun = true なので、押すとアプリが開き、この処理はアプリの中で実行される。
struct ConvertClipboardIntent: AppIntent {
    static let title: LocalizedStringResource = "コピーした時間を変換"
    static let description = IntentDescription("コピーしている文章から日時を読み取り、登録した場所の時刻に変換します。")
    static let openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        JisaBridge.onPaste?()
        return .result()
    }
}
