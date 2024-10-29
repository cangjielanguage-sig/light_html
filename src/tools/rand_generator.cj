package light_html.tools

import std.random.Random

public class RandGenerator {
    private static let rand = Random()

    private static let hexRunes = [r'0', r'1', r'2', r'3', r'4', r'5', r'6', r'7', r'8', r'9', r'a', r'b', r'c', r'd', r'e', r'f']

    /**
     * Generate a fixed length random string based on the given candidate characters
     */
    public static func randStr(size!: Int, candidates!: Array<Rune>): String {
        let builder = StringBuilder()
        for (_ in 0..size) {
            let index = rand.nextInt64(candidates.size)
            builder.append(candidates[index])
        }
        builder.toString()
    }

    /**
     * Generate a string of random letters of fixed length
     */
    public static func randLetters(size!: Int, twoCases!: Bool = false): String {
        let builder = StringBuilder()
        for (_ in 0..size) {
            let num = rand.nextInt64(26)
            let coin = if (twoCases && rand.nextInt64(2) == 0) { 97 } else { 65 }
            builder.append(Rune(coin + num))
        }
        builder.toString()
    }

    /**
     * Generate a fixed length hex string
     */
    public static func randHexStr(size!: Int): String {
        let builder = StringBuilder()
        for (_ in 0..size) {
            let index = rand.nextInt64(hexRunes.size)
            builder.append(hexRunes[index])
        }
        builder.toString()
    }
}