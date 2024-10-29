package light_html.core

import std.collection.ArrayList

import light_html.constant.LF
import light_html.tools.Queue

/**
 * An collection of html elements
 * The collection can not be modified, but internal element can
 * Elements will be traversed by breadth-first-search if it is need to
 */
open public class Elements <: Iterable<Element> & ToString {
    protected let _elements = ArrayList<Element>()

    public override func iterator(): Iterator<Element> {
        ElementsIterator(this)
    }

    /**
     * Tree of all elements
     */
    public prop elements: ArrayList<Element> {
        get() {
            this._elements
        }
    }

    /**
     * Get element by index
     */
    public operator func [](index: Int64): Element {
        _elements[index]
    }

    /**
     * Set element by index
     */
    public operator func [](index: Int64, value!: Element): Unit {
        _elements[index] = value
    }

    /**
     * Use css selectors to get specific elements.
     */
    public func select(selectorStr: String): Elements {
        Selector(selectorStr).select(this)
    }

    public func toString(): String {
        let builder = StringBuilder()
        for (el in elements) {
            builder.append(el.toHtml())
            builder.append(LF)
        }
        builder.toString().trimAsciiEnd()
    }
}

/**
 * Iterator of class Elements
 */
public class ElementsIterator <: Iterator<Element> {
    let _queue = Queue<Element>()

    init(elements: Elements) {
        let queue = Queue<Element>()
        for (el in elements._elements) {
            queue.offer(el)
        }
        while (!queue.isEmpty()) {
            let el = queue.poll().getOrThrow()
            this._queue.offer(el)
            for (sub in el.children) {
                queue.offer(sub)
            }
        }
    }

    public override func next(): ?Element {
        this._queue.poll()
    }
}