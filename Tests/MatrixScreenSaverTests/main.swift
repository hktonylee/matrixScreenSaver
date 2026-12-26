import Foundation
import ScreenSaver

// TAP harness — shared state used by all test files.
var testCount = 0
var failCount = 0

func ok(_ condition: Bool, _ description: String, file: StaticString = #file, line: Int = #line) {
    testCount += 1
    if condition {
        print("ok \(testCount) - \(description)")
    } else {
        print("not ok \(testCount) - \(description)")
        print("  # \(file):\(line)")
        failCount += 1
    }
}

xorshift64Tests()
screenSyncCoordinatorTests()
neoMessageSceneTests()

// Register volatile values in a unique test domain without changing the installed saver.
let defaultsName = "MatrixTests." + UUID().uuidString
let defaults = ScreenSaverDefaults(forModuleWithName: defaultsName)!
MatrixScreenSaverOptions.registerDefaults(in: defaults)
let baseline = MatrixScreenSaverOptions.load(from: defaults)
defaults.register(defaults: [
    "CmdSceneEnabled": true, "Commands": ["obsolete"], "CmdOutputHoldSeconds": 123,
    "CommandsRunInSequence": true, "CommandsShuffleSequence": true,
])
ok(MatrixScreenSaverOptions.load(from: defaults) == baseline, "Legacy command settings are ignored")

ok(!baseline.brightnessBasedChanges, "Rain changes uniformly by default")
var weighted = baseline
weighted.brightnessBasedChanges = true
weighted.save(to: defaults)
let restored = MatrixScreenSaverOptions.load(from: defaults)
ok(restored.rendererConfiguration().sanitized().brightnessBasedChanges,
    "Brightness preference survives saving and reaches the renderer")
defaults.removePersistentDomain(forName: defaultsName)

var malformed = MatrixScreenSaverOptions()
malformed.frameRate = .nan
malformed.rainDensity = .infinity
malformed.neoMessageSpeedFactor = .nan
malformed.errorRate = .infinity
malformed.scanLinesIntensity = .nan
ok(malformed.sanitized() == MatrixScreenSaverOptions(), "Nonfinite settings revert to defaults")
malformed.characterWidth = .max
malformed.characterHeight = .max
let bounded = malformed.sanitized()
ok(bounded.characterWidth == 24 && bounded.characterHeight == 46,
    "Oversized glyph allocations are bounded by the largest preset")

nativeMatrixRendererTests()
metalGlyphRasterizerTests()
wallpaperPlaybackStateTests()
sharedWallpaperFrameTests()

print("1..\(testCount)")
exit(failCount == 0 ? 0 : 1)
