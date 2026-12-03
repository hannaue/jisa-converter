import AppIntents
import SwiftUI
import WidgetKit

/// コントロールセンター（右上から下にスワイプ）に置けるボタン
@main
struct JisaControlsBundle: WidgetBundle {
    var body: some Widget {
        ConvertClipboardControl()
    }
}

struct ConvertClipboardControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "app.jisaconverter.Jisa.convertClipboard") {
            ControlWidgetButton(action: ConvertClipboardIntent()) {
                Label("時差変換", systemImage: "clock.arrow.2.circlepath")
            }
        }
        .displayName("時差変換")
        .description("コピーした文章の時間を、各地の時刻に変換します。")
    }
}
