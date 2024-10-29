package light_html.exception

/**
 * Error of parsing html tokens
 */
public class HtmlTokenException <: Exception {
    public init(msg: String) {
        super(msg)
    }
}

/**
 * Error of parsing css selector
 */
public class SelectorException <: Exception {
    public init(msg: String) {
        super(msg)
    }
}