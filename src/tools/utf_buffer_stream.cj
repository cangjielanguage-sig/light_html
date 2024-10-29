package light_html.tools

import std.io.InputStream

const bufLen = 1024

/**
 * The stream buffer of utf charactor set
 */
public class UTFBufferStream<S> where S <: InputStream {
    let ins: S

    var size = 0

    var utfBuffer = Array<UInt8>(bufLen << 1, repeat: 0)
    
    /**
     * Public constructor
     */
    public init (ins: S) {
        this.ins = ins
    }

    /**
     * Read string as utf format and handle each rune of it
     */
    public func handleEachRune(callback: (Rune) -> Unit) {
        let buf = Array<UInt8>(bufLen, repeat: 0)
        var len = 0
        while (true) {
            len = ins.read(buf)
            if (len == 0) {
                break
            }
            let index = if (len < buf.size) { len - 1 } else { getLastAsciiIndex(buf, len) }
            if (index == -1) {
                promiseSizeEnough(len + size)
                buf.copyTo(utfBuffer, 0, size, len)
                size += len
                continue
            }
            let data = Array<UInt8>(index + 1 + size, repeat: 0)
            utfBuffer.copyTo(data, 0, 0, size)
            buf.copyTo(data, 0, size, index + 1)
            for (rn in String.fromUtf8(data).toRuneArray()) {
                if (rn == r'\r') {
                    continue
                }
                callback(rn)
            }
            utfBuffer = Array<UInt8>(bufLen << 1, repeat: 0)
            if (len == buf.size && index < len) {
                size = len - index - 1
                buf.copyTo(utfBuffer, index + 1, 0, size)
            }
        }
    }

    func promiseSizeEnough(needSize: Int64) {
        while (needSize > utfBuffer.size) {
            let newBuffer = Array<UInt8>(utfBuffer.size << 1, repeat: 0)
            utfBuffer.copyTo(newBuffer, 0, 0, utfBuffer.size)
            utfBuffer = newBuffer

        }
    }

    func getLastAsciiIndex(buf: Array<UInt8>, len: Int64): Int64 {
        for (i in (len - 1)..-1: -1) {
            if (buf[i] < 128) {
                return i
            }
        }
        -1
    }
}