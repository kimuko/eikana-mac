import EikanaKit
import Foundation

// 使い方: MakeIcon <出力先.iconset>
let dir = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = "icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"
        guard let png = Artwork.appIconPNG(pixels: size * scale) else { fatalError("描画に失敗: \(name)") }
        try png.write(to: dir.appending(path: name))
    }
}
