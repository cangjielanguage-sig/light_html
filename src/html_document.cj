package light_html

import std.collection.ArrayList
import std.io.InputStream

import light_html.core.{Element, Elements, HtmlParser}
import light_html.tools.UTFBufferStream

/**
 * Html document
 */
public class HtmlDocument <: Elements {
    /**
     * Create a Html document instance through string content
     */
    public static func fromStr(doc: String): HtmlDocument {
        let document = HtmlDocument()
        let parser = HtmlParser()
        for (rn in doc.toRuneArray()) {
            parser.parse(rn)
        }
        parser.finish()
        document.elements.appendAll(parser.toElementList())
        document
    }

    /**
     * Create a Html document instance through input stream
     * Using this overload function can save more runtime memory
     */
    public static func fromStream(ins: InputStream): HtmlDocument {
        let document = HtmlDocument()
        let parser = HtmlParser()
        UTFBufferStream<InputStream>(ins).handleEachRune({rn => parser.parse(rn)})
        parser.finish()
        document.elements.appendAll(parser.toElementList())
        document
    }

    /**
     * Find only one element by id
     */
    public func getElementById(id: String): ?Element {
        for (el in this) {
            if (el.id == id) {
                return el
            }
        }
        None
    }

    /**
     * Find elements by class name
     */
    public func getElementByClassName(className: String): Elements {
        return select("." + className)
    }

    /**
     * Find elements by class name
     */
    public func getElementByTagName(tagName: String): Elements {
        return select(tagName)
    }
}