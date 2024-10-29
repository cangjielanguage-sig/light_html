package light_html.tools

import std.collection.{ArrayList}

/**
 * Enhance of class ArrayList
 */
public interface ArrayListEnhancer<E> {
    /**
     * Filter elements by conditions which are offered by callback function
     */
    func filter(callback: (E) -> Bool): ArrayList<E>

    /**
     * Check there is any elment which meets the requirements exists in this ArrayList
     */
    func any(callback: (E) -> Bool): Bool
}

extend<E> ArrayList<E> <: ArrayListEnhancer<E> {
    public func filter(callback: (E) -> Bool): ArrayList<E> {
        let newList = ArrayList<E>()
        for (it in this) {
            if (callback(it))  {
                newList.append(it)
            }
        }
        newList
    }

    public func any(callback: (E) -> Bool): Bool {
        for (it in this) {
            if (callback(it)) {
                return true
            }
        }
        false
    }

    /**
     * Convert element to another type and collect into a new ArrayList
     */
    public func map<V>(callback: (E) -> ?V): ArrayList<V> {
        let res = ArrayList<V>()
        for (it in this) {
            let opt = callback(it)
            if (opt.isSome()) {
                res.append(opt.getOrThrow())
            }
        }
        res
    }
}