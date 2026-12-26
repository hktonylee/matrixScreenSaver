/// Tests name substitution and fallback in the Neo intro.
func neoMessageSceneTests() {
    let customLines = NeoMessageScene.lines(forName: "Trinity")
    ok(
        customLines.first == "Wake up, Trinity...",
        "NeoMessageScene: lines(forName:) uses custom name")
    ok(
        customLines.last == "Knock, knock, Trinity.",
        "NeoMessageScene: lines(forName:) uses custom name in closing line")

    let fallbackLines = NeoMessageScene.lines(forName: "")
    ok(fallbackLines.first == "Wake up, Neo...", "NeoMessageScene: empty name falls back to Neo")

    let whitespaceLines = NeoMessageScene.lines(forName: "   \t  ")
    ok(
        whitespaceLines.first == "Wake up, Neo...",
        "NeoMessageScene: whitespace name falls back to Neo")
}
