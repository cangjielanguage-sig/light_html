package light_html.tools

import std.collection.{LinkedList, LinkedListNode}

/**
 * Tail insertion queue
 */
public class Queue<E> <: Collection<E> {
    let linkedList = LinkedList<E>()

    public func offer(el: E): Unit {
        linkedList.append(el)
    }

    public func poll(): ?E {
        linkedList.popFirst()
    }

    public prop size: Int64 {
        get() {
            linkedList.size
        }
    }

    public func isEmpty(): Bool {
        size == 0
    }
    
    public func iterator(): Iterator<E> {
        linkedList.iterator()
    }

    public func clear() {
        linkedList.clear()
    }
}

extend<E> Queue<E> <: ToString where E <: ToString {
    public func toString(): String {
        linkedList.toString()
    }
}

/**
 * Head insertion stack
 */
public class Stack<E> <: Collection<E> {
    let linkedList = LinkedList<E>()

    var first: Option<LinkedListNode<E>> = None 

    public func push(el: E): Unit {
        if (linkedList.isEmpty()) {
            first = linkedList.append(el)
        } else {
            first = linkedList.insertBefore(first.getOrThrow(), el)
        }
    }

    public func pop(): ?E {
        if (first.isNone()) {
            return None
        }
        let head = first.getOrThrow()
        first = head.next
        linkedList.popFirst()
    }

    public prop size: Int64 {
        get() {
            linkedList.size
        }
    }

    public func isEmpty(): Bool {
        size == 0
    }
    
    public func iterator(): Iterator<E> {
        linkedList.iterator()
    }

    public func clear() {
        linkedList.clear()
    }

    /**
     * The target stack push each element that this stack pops
     */
    public func pourElements(target: Stack<E>) {
        while (!this.isEmpty()) {
            match(pop()) {
                case Some(el) => target.push(el)
                case None => continue
            }
        }
    }
}

extend<E> Stack<E> <: ToString where E <: ToString {
    public func toString(): String {
        linkedList.toString()
    }
}