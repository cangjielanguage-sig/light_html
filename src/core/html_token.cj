package light_html.core

import std.collection.HashMap

/**
 * Type of html syntax token
 */
enum TokenType {
    Open | Close | Text

    func isOpen(): Bool {
        match(this) {
            case Open => true
            case _ => false
        }
    }

    func isClose(): Bool {
        match(this) {
            case Close => true
            case _ => false
        }
    }

    func isText(): Bool {
        match(this) {
            case Text => true
            case _ => false
        }
    }
}

/**
 * Html syntax token
 */
class HtmlToken {
    let _name: String

    let _tokenType: TokenType

    let _attrs =  HashMap<String, ?String>()

    init(name!: String, tokenType!: TokenType) {
        this._name = name
        this._tokenType = tokenType
    }

    /**
     * The name of this syntax token
     */
    public prop name: String {
        get() {
            this._name
        }
    }

    /**
     * The type of this syntax token
     */
    public prop tokenType: TokenType {
        get() {
            this._tokenType
        }
    }

    /**
     * Get attribute
     */
    public operator func [](attrName: String): ?String {
        _attrs[attrName]
    }

    /**
     * Set attribute
     */
    public operator func [](attrName: String, value!: String): Unit {
        _attrs.put(attrName, value)
    }
}

extend HtmlToken <: ToString {
    public func toString(): String {
        if (_tokenType.isClose()) {
            return "</${_name}>"
        }
        if (_tokenType.isText()) {
            return _name
        }
        let builder = StringBuilder()
        builder.append("<${_name}")
        for (attr in _attrs) {
            match(attr[1]) {
                case Some(el) => builder.append(' ${attr[0]}="${el}"')
                case None => builder.append(" ${attr[0]}")
            }
        }
        match(_tokenType) {
            case Open => builder.append(">")
            case _ => builder
        }
        builder.toString()
    }
}