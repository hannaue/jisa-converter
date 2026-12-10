import AppIntents
import Foundation

/// アプリ本体とつなぐための入り口。アプリの起動時に中身を入れる（コントロールの拡張機能の中では空のまま）
@MainActor
enum JisaBridge {
    static var onPaste: (() -> Void)?
}

/// コントロールのボタンで開くアプリの画面
enum JisaScreen: String, AppEnum {
    case convertClipboard

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "時差の画面"
    static let caseDisplayRepresentations: [JisaScreen: DisplayRepresentation] = [
        .convertClipboard: "コピーした時間を変換",
    ]
}

/// コントロールセンターのボタンなどから使う：コピーした文章を時差アプリで変換する。
/// Apple の推奨どおり OpenIntent にしているので、押すとアプリが開き、この処理はアプリの中で実行される。
struct ConvertClipboardIntent: OpenIntent {
    static let title: LocalizedStringResource = "コピーした時間を変換"
    static let description = IntentDescription("コピーしている文章から日時を読み取り、登録した場所の時刻に変換します。")

    @Parameter(title: "画面", default: .convertClipboard)
    var target: JisaScreen

    @MainActor
    func perform() async throws -> some IntentResult {
        JisaBridge.onPaste?()
        return .result()
    }
}
