package light_html.core

import std.collection.{ArrayList, HashMap}

import light_html.exception.HtmlTokenException
import light_html.tools.Stack

enum Status <: ToString{
    BGN | TAG_L_BKT | V_DECL | COMMENT_BGN | COMMENT | COMMENT_END0 | COMMENT_END1 | TAG_NAME_BGN | TAG_NAME_END | ATTR_NAME | ATTR_VALUE_BGN | ATTR_VALUE | TEXT

    public func toString(): String {
        match(this) {
            case BGN => "BGN"
            case TAG_L_BKT => "TAG_L_BKT"
            case V_DECL => "VER_DECL"
            case COMMENT_BGN => "COMMENT_BGN"
            case COMMENT => "COMMENT"
            case COMMENT_END0 => "COMMENT_END0"
            case COMMENT_END1 => "COMMENT_END1"
            case TAG_NAME_BGN => "TAG_NAME_BGN"
            case TAG_NAME_END => "TAG_NAME_END"
            case ATTR_NAME => "ATTR_NAME"
            case ATTR_VALUE_BGN => "ATTR_VALUE_BGN"
            case ATTR_VALUE => "ATTR_VALUE"
            case TEXT => "TEXT"
        }
    }
}

/**
 * A parser used for parsing html
 */
public class HtmlParser {
    let tokens = ArrayList<HtmlToken>()

    let attrs = HashMap<String, ?String>()

    var status:Status = BGN

    var cache = StringBuilder()

    var index = 0

    var name = StringBuilder()

    var attrName = StringBuilder()

    var attrValue = StringBuilder()

    /**
     * Convert html syntax tokens to html element
     */
    public func toElementList(): ArrayList<Element> {
        let list = ArrayList<Element>()
        let stack = Stack<ElementBuilder>()
        let subs = Stack<ElementBuilder>()
        let countMap = HashMap<String, Int64>()
        for (token in tokens) {
            match (token.tokenType) {
                case Close => {=>
                    if (token.tokenType.isClose() && !hasOpenTag(countMap, token.name)) {
                        return
                    }
                    while (!stack.isEmpty()) {
                        let elBuilder = stack.pop().getOrThrow()
                        if (!elBuilder.isTag) {
                            subs.push(elBuilder)
                        } else if (elBuilder.name != token.name || elBuilder.hasClosed) {
                            if (!elBuilder.hasClosed) {
                                elBuilder.isClose = true
                            }
                            subs.push(elBuilder)
                        } else if (token.tokenType.isClose()) {
                            elBuilder.subElements.appendAll(subs)
                            elBuilder.hasClosed = true
                            subs.clear()
                            if (stack.isEmpty()) {
                                list.append(elBuilder.buildTag())
                            } else {
                                stack.push(elBuilder)
                            }
                            break
                        }
                    }
                }()
                case _ => {=>
                    let elBuilder = ElementBuilder(token)
                    elBuilder.attrs.putAll(token._attrs)
                    if (!token.tokenType.isText()) {
                        countMap.put(token.name, countMap.get(token.name).getOrDefault({=> 0}) + 1)
                    } else if (stack.isEmpty()) {
                        list.append(elBuilder.buildTag())
                        return
                    }
                    stack.push(elBuilder)
                }()
            }
        }
        if (stack.size > 0) {
            for (builder in stack) {
                list.append(builder.buildTag())
            }
        }
        list
    }

    func hasOpenTag(map: HashMap<String, Int64>, tokenName: String): Bool {
        if (!map.contains(tokenName)) {
            return false
        }
        let count = map.get(tokenName).getOrThrow()
        if (count == 0) {
            return false
        }
        map.put(tokenName, count - 1)
        return true
    }

    /**
     * finish parsing html
     */
    public func finish() {
        if (!isParsing()) {
            return
        }
        let text = cache.toString().trimAscii()
        if (text.size > 0) {
            tokens.append(HtmlToken(name: text, tokenType: Text))
        }
    }

    func isParsing(): Bool {
        match(status) {
            case COMMENT | COMMENT_END0 | COMMENT_END1 => false
            case _ => true
        }
    }

    /**
     * Parse html by analyzing each charactor
     */
    public func parse(rn: Rune) {
        cache.append(rn)
        match(status) {
            case BGN => handleBegin(rn)
            case TAG_L_BKT => handleLeftBucket(rn)
            case V_DECL => handleVDecl(rn)
            case COMMENT_BGN => handleCommentBegin(rn)
            case COMMENT => handleComment(rn)
            case COMMENT_END0 => handleCommentEnd0(rn)
            case COMMENT_END1 => handleCommentEnd1(rn)
            case TAG_NAME_BGN => handleTagNameBegin(rn)
            case TAG_NAME_END => handleTagNameEnd(rn)
            case ATTR_NAME => handleAttrName(rn)
            case ATTR_VALUE_BGN => handleAttrValueBegin(rn)
            case ATTR_VALUE => handleAttrValue(rn)
            case TEXT => handleText(rn)
        }
    }

    func handleBegin(rn: Rune) {
        if (rn.isAsciiWhiteSpace()) {
            return
        }
        if (rn == r'<') {
            index = cache.size - 1
            status = TAG_L_BKT
            return
        }
        status = TEXT
    }

    func handleLeftBucket(rn: Rune) {
        if (rn == r'<') {
            index = cache.size - 1
            return
        }
        if (rn.isAsciiWhiteSpace()) {
            status = TEXT
            return
        }
        if (rn == r'!') {
            status = V_DECL
            return
        } 
        status = TAG_NAME_BGN
        name.append(rn)
    }

    func handleVDecl(rn: Rune) {
        if (rn == r'>') {
            status = BGN
            cache = StringBuilder()
            return
        }
        if (rn == r'-') {
            status = COMMENT_BGN
        }
    }

    func handleCommentBegin(rn: Rune) {
        if (rn == r'>') {
            status = BGN
            cache = StringBuilder()
            return
        }
        if (rn == r'-') {
            status = COMMENT
        }
    }

    func handleComment(rn: Rune) {
        if (rn == r'-') {
            status = COMMENT_END0
        }
    }

    func handleCommentEnd0(rn: Rune) {
        if (rn == r'-') {
            status = COMMENT_END1
            return
        }
        status = COMMENT
    }

    func handleCommentEnd1(rn: Rune) {
        if (rn == r'>') {
            status = BGN
            cache = StringBuilder()
            return
        }
        status = COMMENT
    }

    func handleTagNameBegin(rn: Rune) {
        if (rn == r'>') {
            newHtmlToken()
            return
        }
        if (rn == r'<') {
            index = cache.size - 1
            status = TAG_L_BKT
            name = StringBuilder()
            return
        }
        if (rn.isAsciiWhiteSpace()) {
            status = TAG_NAME_END
            return
        }   
        name.append(rn)
    }

    func handleTagNameEnd(rn: Rune) {
        if (rn.isAsciiWhiteSpace() || rn == r'/') {
            return
        }
        if (rn == r'<') {
            index = cache.size - 1
            status = TAG_L_BKT
            return
        }
        if (rn == r'>') {
            newHtmlToken()
            return
        }
        if (rn == r'=' || rn == r'"') {
            throw HtmlTokenException("Bad html grammar in tag <${name}>.")
        }
        attrName.append(rn)
        status = ATTR_NAME
    }

    func handleAttrName(rn: Rune) {
        if (rn.isAsciiWhiteSpace() || rn == r'>') {
            attrs.put(attrName.toString(), None)
            attrName = StringBuilder()
            status = TAG_NAME_END
            if (rn == r'>') {
                newHtmlToken()
            }
            return
        }
        if (rn == r'=') {
            status = ATTR_VALUE_BGN
            return 
        }
        if (rn == r'/') {
            return
        }
        attrName.append(rn)
    }

    func handleAttrValueBegin(rn: Rune) {
        if (rn.isAsciiWhiteSpace()) {
            throw HtmlTokenException("Bad html grammar. There is nothing after attribute `${attrName}=` in tag <${name}>")
        }
        if (rn == r'"') {
            status = ATTR_VALUE
        } else {
            throw HtmlTokenException("Bad html grammar. There is invalid charactor `${rn}` after attribute `${attrName}=` in tag <${name}>")
        }
    }

    func handleAttrValue(rn: Rune) {
        if (rn == r'"') {
            attrs.put(attrName.toString(), attrValue.toString())
            attrName = StringBuilder()
            attrValue = StringBuilder()
            status = TAG_NAME_END
            return
        }
        attrValue.append(rn)
    }

    func handleText(rn: Rune) {
        if (rn == r'<') {
            index = cache.size - 1
            status = TAG_L_BKT
        }
    }

    func newHtmlToken() {
        if (index > 0) {
            let text = cache.toString()[0..index].trimAscii()
            if (!text.isAsciiBlank()) {
                tokens.append(HtmlToken(name: text, tokenType: Text))
            }
        }
        let name = this.name.toString()
        let isClose = name.startsWith("/")
        let tokenName = if (isClose) {
            name[1..]
        } else if (name.endsWith("/")) {
            name[0..name.size - 1]
        } else {
            name
        }
        let htmlToken = HtmlToken(name: tokenName, tokenType: if (isClose){ Close } else { Open })
        htmlToken._attrs.putAll(attrs)
        tokens.append(htmlToken)
        reset()
    }

    func reset() {
        status = BGN
        index = 0
        attrs.clear()
        cache = StringBuilder()
        name = StringBuilder()
        attrName = StringBuilder()
        attrValue = StringBuilder()
    }
}

extend HtmlParser <: ToString {
    public func toString(): String {
        tokens.toString()
    }
}