package light_html.core

import std.collection.{ArrayList, HashSet}

import light_html.exception.SelectorException

enum SelectorStatus {
    START | TAG | CLZ | ID 
}

enum SelectorType {
    DEFAULT | CHILD | SIBLING
}

/**
 * Main api of css selector
 */
public class Selector {
    let selectorGroup = ArrayList<ArrayList<CssSelector>>()

    var name = StringBuilder()

    var status = START

    var selectorType = DEFAULT

    public init(selector: String) {
        var group = ArrayList<CssSelector>()
        for (rn in (selector + " ").toRuneArray()) {
            if (rn == r',') {
                selectorGroup.append(group)
                group = ArrayList<CssSelector>()
                continue
            }
            let selector = match(status) {
                case START => handleBegin(rn)
                case _ => handleName(rn)
            }
            match (selector) {
                case Some(slct) => group.append(slct)
                case None => continue
            }
        }
        selectorGroup.append(group)
    }

    func handleBegin(rn: Rune): ?CssSelector {
        if (rn.isAsciiWhiteSpace()) {
            return None
        }
        if (rn.isAsciiLetter()) {
            name.append(rn)
            status = TAG
            return None
        }
        if (rn == r'.') {
            status = CLZ
            return None
        }
        if (rn == r'#') {
            status = ID
            return None
        } else if (rn == r'>') {
            selectorType = CHILD
            return None
        } else if (rn == r'+') {
            selectorType = SIBLING
            return None
        }
        throw SelectorException("Bad grammar of css selector. Rune: ${rn}")
    }

    func handleName(rn: Rune): ?CssSelector {
        if (rn != r' ') {
            name.append(rn)
            return None
        }
        let st = status
        status = START
        let tp = selectorType
        selectorType = DEFAULT
        let selectorName = name.toString()
        name = StringBuilder()
        let selector: ?CssSelector = match(st) {
            case TAG => TagNameSelector(selectorName)
            case CLZ => ClassNameSelector(selectorName)
            case ID => IdSelector(selectorName)
            case _ => None
        }
        match (tp) {
            case DEFAULT => selector
            case CHILD => ChildSelector(selector.getOrThrow())
            case SIBLING => SiblingSelector(selector.getOrThrow())
        }
    }

    /**
     * Select elements by this selector
     */
    public func select(elements: Elements): Elements {
        let res = Elements()
        let set = HashSet<String>()
        for (group in selectorGroup) {
            var els = elements
            for (selector in group) {
                els = selector.select(els)
            }
            for (el in els.elements) {
                if (set.contains(el._ident)) {
                    continue
                }
                set.put(el._ident)
                res.elements.append(el)
            }
        }
        res
    }
}

extend Selector <: ToString {
    public func toString(): String {
        selectorGroup.toString()
    }
}