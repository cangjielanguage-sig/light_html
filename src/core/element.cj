package light_html.core

import std.collection.{ArrayList, HashMap}

import light_html.tools.{ArrayListEnhancer, RandGenerator}
import light_html.constant.{LF, INDENT}

/**
 * Html element
 */
public class Element {
    let _ident = RandGenerator.randLetters(size: 10, twoCases: true)

    let _name: String

    let _parent: ?Element

    let _isClose: Bool

    let _innerElements = ArrayList<Element>()

    let _children = ArrayList<Element>()

    let _attrs = HashMap<String, ?String>()

    var _classes = Array<String>()

    var _id = String.empty

    /**
     * Only private constructor
     */
    private init(name: String, parent: ?Element, isClose: Bool) {
        this._parent = parent
        this._name = name
        this._isClose = isClose
    }

    /**
     * Name of this element
     */
    public prop name: String {
        get() {
            this._name
        }
    }

    /**
     * Attribute id value of this element
     */
    public mut prop id: String {
        get() {
            this._id
        }
        set(id) {
            this._id = id
        }
    }

    /**
     * Attribute class value of this element
     */
    public mut prop classes: Array<String> {
        get() {
            this._classes
        }
        set(classes) {
            this._classes = classes
        }
    }

    /**
     * Super element of this element
     */
    public prop parent: ?Element {
        get() {
            this._parent
        }
    }

    /**
     * Sub elements of this element
     */
    public prop children: ArrayList<Element> {
        get() {
            this._children
        }
    }

    /**
     * Sub elements of this element
     */
    public prop attrs: HashMap<String, ?String> {
        get() {
            this._attrs
        }
    }

    public mut prop innnerHtml: String {
        get() {
            let builder = StringBuilder()
            for (el in this._innerElements) {
                builder.append(el.toHtml())
                builder.append("\n")
            }
            builder.toString().trimEnd()
        }
        set(innerHtml) {
            this._innerElements.clear()
            let parser = HtmlParser()
            for (rn in innerHtml.toRuneArray()) {
                parser.parse(rn)
            }
            parser.finish()
            this._innerElements.appendAll(parser.toElementList())
            for (el in this._innerElements) {
                if (!el.isOnlyText) {
                    children.append(el)
                }
            }
        }
    }

    /**
     * Text in tags
     */
    public mut prop innerText: Array<String> {
        get() {
            _innerElements.filter({el => el.name.startsWith("#")}).map<String>({el => el.name[1..]}).toArray()
        }
        set(innerText) {
            _innerElements.clear()
            _children.clear()
            let builder = StringBuilder()
            for (text in innerText) {
                builder.append(text)
                builder.append(" ")
            }
            _innerElements.append(Element.newTag(name: builder.toString().trimEnd(), parent: this))
        }
    }

    /**
     * Check if this element represents pure text 
     */
    public prop isOnlyText: Bool {
        get() {
            name.startsWith("#")
        }
    }

    /**
     * Get sub element by index
     */
    public operator func [](index: Int64): Element {
        children[index]
    }

    /**
     * Get attribute
     */
    public operator func [](attrName: String): ?String {
        attrs[attrName]
    }

    /**
     * Set attribute
     */
    public operator func [](attrName: String, value!: ?String): Unit {
        attrs.put(attrName, value)
    }

    /**
     * Add one child element
     */
    public func appendChild(el: Element): Unit {
        _innerElements.append(el)
        if (!el.isOnlyText) {
            _children.append(el)
        }
    }

    /**
     * Convert an element to the string of html format
     */
    public func toHtml(indent!: Int64 = 0): String {
        if (isOnlyText) {
            return INDENT * indent + name[1..]
        }
        let builder = StringBuilder()
        builder.append(INDENT * indent)
        builder.append("<${name}")
        for (el in attrs) {
            match(el[1]) {
                case Some(val) => builder.append(' ${el[0]}="${val}"')
                case None => builder.append(' ${el[0]}')
            }
        }
        if (_isClose) {
            builder.append("/>")
            return builder.toString()
        }
        builder.append(">")
        if (_innerElements.size == 0) {
            builder.append("</${name}>")
            return builder.toString()
        }
        builder.append(LF)
        for (el in _innerElements) {
            builder.append(el.toHtml(indent: indent + 1))
            builder.append(LF)
        }
        builder.append(INDENT * indent)
        builder.append("</${name}>")
        builder.toString()
    }

    public operator func ==(other: Element): Bool {
        this._ident == other._ident
    }

    /**
     * A static instance factory for creating a html tag
     */
    public static func newTag(name!: String, parent!: ?Element = None, isClose!: Bool = false): Element {
        Element(name, parent, isClose)
    }

    /**
     * A static instance factory for creating pure text
     */
    public static func newText(text!: String, parent!: ?Element = None) {
        newTag(name: "#${text}", parent: parent)
    }
}

extend Element <: ToString {
    public func toString(): String {
        if (isOnlyText) {
            return name[1..]
        }
        let builder = StringBuilder()
        builder.append("<${name}")
        for (el in attrs) {
            match(el[1]) {
                case Some(val) => builder.append(' ${el[0]}="${val}"')
                case None => builder.append(' ${el[0]}')
            }
        }
        if (_isClose) {
            builder.append("/>")
            return builder.toString()
        }
        builder.append("></${name}>")
        builder.toString()
    }
}

/**
 * Builder of html element
 */
class ElementBuilder <: ToString {
    let _isTag: Bool

    var _name: String = ""

    var _parent: ?Element = None

    var _isClose: Bool = false

    var _hasClosed: Bool = false

    let _attrs = HashMap<String, ?String>()

    let _subElements = ArrayList<ElementBuilder>()

    public init(token: HtmlToken) {
        this._isTag = !token.tokenType.isText()
        this._name = token.name
    }

    public prop isTag: Bool {
        get() {
            this._isTag
        }
    }

    public mut prop name: String {
        get() {
            this._name
        }
        set(name) {
            this._name = name
        }
    }

    public mut prop parent: ?Element {
        get() {
            this._parent
        }
        set(parent) {
            this._parent = parent
        }
    }

    public mut prop isClose: Bool {
        get() {
            this._isClose
        }
        set(isClose) {
            this._isClose = isClose
        }
    }

    public mut prop hasClosed: Bool {
        get() {
            this._hasClosed
        }
        set(hasClosed) {
            this._hasClosed = hasClosed
        }
    }

    public prop attrs: HashMap<String, ?String> {
        get() {
            this._attrs
        }
    }

    public prop subElements: ArrayList<ElementBuilder> {
        get() {
            this._subElements
        }
    }

    public func buildTag(): Element {
        if (!_isTag) {
            return Element.newText(text: name, parent: parent)
        }
        let newEl = Element.newTag(name: name, parent: parent, isClose: isClose)
        for (attr in attrs) {
            newEl[attr[0]] = attr[1]
            if (attr[0] == "id") {
                newEl.id = attr[1].getOrDefault({=> String.empty})
                continue
            }
            if (attr[0] == "class") {
                let val = attr[1].getOrDefault({=> String.empty})
                newEl.classes = val.split(" ", removeEmpty: true)
            }
        }
        for (subElement in subElements) {
            subElement.parent = newEl
            newEl.appendChild(subElement.buildTag())
        }
        newEl
    }

    public func toString(): String {
        if (isTag) {
            let builder = StringBuilder()
            builder.append("<${name}>")
            builder.append("(")
            for (sub in subElements) {
                builder.append(sub.toString())
                builder.append(", ")
            }
            builder.toString().trimEnd(", ") + ")"
        } else {
            name
        }
    }
}