<div align="center">
    <h1>light_html</h1>
</div>

<div align="center">
    <img src="./info.png">
</div>


### 简介

**Light_Html** 是 cangjie 的轻量级 html 库，能够解析 html 文档生成 cangjie 的文档对象、对 html 元素进行增删改、使用 CSS 选择器操作元素等功能。


### 开始使用

Light_Html支持 **直接解析字符串** 以及 **流式解析**，后者更节省运行时内存，适合分析占用空间较大的html文件。

- 直接解析字符串：

```cj
import light_html.HtmlDocument

main(): Unit {
	let htmlCode = "<div>Hello Light_Html</div>"
	let document = HtmlDocument.fromStr(htmlCode)
    println(document) // 可查看解析后的html文档结构
}
```



- 流式解析

先准备 html 文件，虚拟路径为 `/usr/cm/index.html`：

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Light_Html powered by Cangjie</title>
</head>
<body>
    <div id="d1">
        <p>Light_Html can easily parse html code to a cangjie's html document object.</p>
        What do you want?
        <input type="text">
        <br/>
        Call me and join this poject <button>OK</button>
        <!-- https://gitcode.com/Casey_Mighty/light_html/overview -->
    </div>

    <script>
        console.log("Light_Html Designed by Casey_Mighty")
    </script>
</body>
</html>
```

使用流式解析相关API：

```cj
import std.fs.*

import light_html.HtmlDocument

main(): Unit {
    let file = File.openRead("/usr/cm/index.html")
    let document = HtmlDocument.fromStream(file)
    println(document)
}
```

以上打印结果为：

```html
<html lang="en">
    <head>
        <meta charset="UTF-8"/>
        <title>
            Light_Html powered by Cangjie
        </title>
    </head>
    <body>
        <div id="d1">
            <p>
                Light_Html can easily parse html file to a cangjie's html document object.
            </p>
            What do you want?
            <input type="text"/>
            <br/>
            Call me and join this poject
            <button>
                OK
            </button>
        </div>
        <script>
            console.log("Light_Html Designed by Casey_Mighty")
        </script>
    </body>
</html>
```

（注意：当前版本下不会解析html的版本声明，即 `<!doctype html>`。）



Light_html 支持直接改变 **节点内部的HTML结构**

```cj
import light_html.HtmlDocument

main(): Unit {
	let htmlCode = "<div>Hello Light_Html</div>"
	let document = HtmlDocument.fromStr(htmlCode)
    document.elements[0].innnerHtml = "<p>Hello <b>Light_Html</b></p>"
    println(document)
}
```

将得到：

```html
<div>
    <p>
        Hello
        <b>
            Light_Html
        </b>
    </p>
</div>
```

### CSS选择器

LIght_Html 支持通过 **CSS 的选择器** 快速选中文档中的元素（不支持伪类选择器）：

```cj
import light_html.HtmlDocument
import light_html.core.Elements

main(): Unit {
	let htmlCode = """
<body>
    <h1>This is a header</h1>
    <div id="main">
        <div class="box">
            <p>This is box 1</p>
        </div>
        <div class="box">
            <p>This is box 2</p>
        </div>
        <div class="box">
            <h1>This is a header</h1>
        </div>
    </div>
</body>	
	"""
	let document = HtmlDocument.fromStr(htmlCode)
    println(document.select("h1"))
    println()
    println(document.select("#main"))
    println()
    println(document.select(".box"))
}
```

打印结果为：

```html
<h1>
    This is a header
</h1>
<h1>
    This is a header
</h1>

<div id="main">
    <div class="box">
        <p>
            This is box 1
        </p>
    </div>
    <div class="box">
        <p>
            This is box 2
        </p>
    </div>
    <div class="box">
        <h1>
            This is a header
        </h1>
    </div>
</div>

<div class="box">
    <p>
        This is box 1
    </p>
</div>
<div class="box">
    <p>
        This is box 2
    </p>
</div>
<div class="box">
    <h1>
        This is a header
    </h1>
</div>
```



