import SwiftUI

extension Color {
    /// 物がたまった晩の赤。
    static let pile = Color(red: 0.812, green: 0.227, blue: 0.133)
    /// 選んだ丸のふち。床の色の上に出るので、暗い画面でも変えない。
    static let pinOutline = Color(red: 0.078, green: 0.161, blue: 0.169)
    /// 画面の地。
    static let ground = adaptive(light: (0.914, 0.957, 0.949), dark: (0.027, 0.157, 0.173))
    /// 地の上の面。
    static let card = adaptive(light: (1, 1, 1), dark: (0.059, 0.247, 0.271))
    static let ink = adaptive(light: (0.078, 0.161, 0.169), dark: (0.918, 0.973, 0.961))
    /// 記録するボタンの地。文字は白。
    static let action = Color(red: 0.055, green: 0.380, blue: 0.408)
    /// 選んでいるもののふちと、文字だけのボタン。
    static let controlAccent = adaptive(light: (0.055, 0.380, 0.408), dark: (0.616, 0.890, 0.875))
    /// 物が残らなかった晩。
    static let clearNight = adaptive(light: (0.827, 0.890, 0.882), dark: (0.169, 0.392, 0.416))

    private typealias RGB = (red: Double, green: Double, blue: Double)

    private static func adaptive(light: RGB, dark: RGB) -> Color {
        Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1)
        })
    }
}
