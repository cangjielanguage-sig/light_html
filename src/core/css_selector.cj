package light_html.core

import std.collection.ArrayList

import light_html.tools.ArrayListEnhancer

/**
 * Selector of Cascading style sheet
 */
public interface CssSelector <: ToString{
    func select(elements: Elements): Elements
}

public class TagNameSelector <: CssSelector {
    public TagNameSelector(let value: String) {
    }

    public func select(elements: Elements): Elements {
        let res = Elements()
        for (el in elements) {
            if (el.name == value) {
                res.elements.append(el)
            }
        }
        res
    }

    public func toString(): String {
        "TagNameSelector(${value})"
    }
}

public class ClassNameSelector <: CssSelector {
    public ClassNameSelector(let value: String) {
    }

    public func select(elements: Elements): Elements {
        let res = Elements()
        for (el in elements) {
            if (el.classes.contains(value)) {
                res.elements.append(el)
            }
        }
        res
    }

    public func toString(): String {
        "ClassNameSelector(${value})"
    }
}

public class IdSelector <: CssSelector {
    public IdSelector(let value: String) {
    }

    public func select(elements: Elements): Elements {
        let res = Elements()
        for (el in elements) {
            if (el.id == value) {
                res.elements.append(el)
            }
        }
        res
    }

    public func toString(): String {
        "IdSelector(${value})"
    }
}

public class AttributeSelector <: CssSelector {
    public AttributeSelector(let value: (String, String)) {
    }

    public func select(elements: Elements): Elements {
        let res = Elements()
        for (el in elements) {
            if (el[value[0]] == Some(value[1])) {
                res.elements.append(el)
            }
        }
        res
    }

    public func toString(): String {
        "AttributeSelector(${value[0]}, ${value[1]})"
    }
}

public class ChildSelector <: CssSelector {
    public ChildSelector(let innerSelector: CssSelector) {
    }

    public func select(elements: Elements): Elements {
        let res = Elements()
        for (el in elements) {
            let els = Elements()
            els.elements.appendAll(el.children)
            let res = innerSelector.select(els)
            res.elements.appendAll(res.elements)
        }
        res
    }

    public func toString(): String {
        "ChildSelector(${innerSelector})"
    }
}

public class SiblingSelector <: CssSelector {
    public SiblingSelector(let innerSelector: CssSelector) {
    }

    public func select(elements: Elements): Elements {
        let res = Elements()
        for (el in elements) {
            let parentOpt = el.parent
            if (parentOpt.isNone()) {
                continue
            }
            let parent = parentOpt.getOrThrow()
            let els = Elements()
            els.elements.appendAll(parent.children)
            let selected = innerSelector.select(els)
            res.elements.appendAll(selected.elements)
        }
        res
    }

    public func toString(): String {
        "SiblingSelector(${innerSelector})"
    }
}

