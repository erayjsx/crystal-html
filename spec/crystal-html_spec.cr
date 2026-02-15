require "./spec_helper"

describe CrystalHTML do
  describe ".build" do
    it "renders a simple div" do
      html = CrystalHTML.build {
        div { text "Hello" }
      }
      html.should eq("<div>Hello</div>")
    end

    it "renders nested elements" do
      html = CrystalHTML.build {
        div {
          p { text "Paragraph" }
          span { text "Inline" }
        }
      }
      html.should eq("<div><p>Paragraph</p><span>Inline</span></div>")
    end

    it "renders attributes with named tuple syntax" do
      html = CrystalHTML.build {
        div(class: "container", id: "main") {
          text "Content"
        }
      }
      html.should eq(%(<div class="container" id="main">Content</div>))
    end

    it "renders attributes with hash syntax" do
      html = CrystalHTML.build {
        div({"class" => "wrapper", "data-value" => "42"}) {
          text "Content"
        }
      }
      html.should eq(%(<div class="wrapper" data-value="42">Content</div>))
    end

    it "converts underscores to hyphens in named tuple keys" do
      html = CrystalHTML.build {
        div(data_value: "test") { text "Hello" }
      }
      html.should eq(%(<div data-value="test">Hello</div>))
    end

    it "renders void tags" do
      html = CrystalHTML.build {
        input(type: "text", name: "email")
        br
        hr
      }
      html.should eq(%(<input type="text" name="email"><br><hr>))
    end

    it "renders void tags with hash attributes" do
      html = CrystalHTML.build {
        img({"src" => "photo.jpg", "alt" => "Photo"})
      }
      html.should eq(%(<img src="photo.jpg" alt="Photo">))
    end

    it "escapes text content for XSS protection" do
      html = CrystalHTML.build {
        p { text "<script>alert('xss')</script>" }
      }
      html.should eq("<p>&lt;script&gt;alert(&#39;xss&#39;)&lt;/script&gt;</p>")
    end

    it "escapes attribute values" do
      html = CrystalHTML.build {
        div(class: "foo\" onclick=\"alert(1)") { text "Safe" }
      }
      html.should eq(%(<div class="foo&quot; onclick=&quot;alert(1)">Safe</div>))
    end

    it "allows raw HTML output" do
      html = CrystalHTML.build {
        div { raw "<strong>Bold</strong>" }
      }
      html.should eq("<div><strong>Bold</strong></div>")
    end

    it "renders comments" do
      html = CrystalHTML.build {
        comment "navigation start"
        nav { text "Menu" }
      }
      html.should eq("<!-- navigation start --><nav>Menu</nav>")
    end

    it "renders doctype" do
      html = CrystalHTML.build {
        doctype
        html {
          head { title { text "Test" } }
          body { p { text "Hello" } }
        }
      }
      html.should eq("<!DOCTYPE html><html><head><title>Test</title></head><body><p>Hello</p></body></html>")
    end

    it "renders inline text content with string argument" do
      html = CrystalHTML.build {
        p "Hello World"
        span "Inline", class: "highlight"
      }
      html.should eq(%(<p>Hello World</p><span class="highlight">Inline</span>))
    end

    it "renders deeply nested structure" do
      html = CrystalHTML.build {
        div(class: "app") {
          header(class: "navbar") {
            nav {
              a("Home", href: "/")
              a("About", href: "/about")
            }
          }
          main {
            section(class: "hero") {
              h1 "Welcome"
              p "Crystal HTML DSL"
            }
          }
          footer {
            p "2026"
          }
        }
      }

      expected = %(<div class="app">) +
        %(<header class="navbar"><nav>) +
        %(<a href="/">Home</a>) +
        %(<a href="/about">About</a>) +
        %(</nav></header>) +
        %(<main><section class="hero">) +
        %(<h1>Welcome</h1>) +
        %(<p>Crystal HTML DSL</p>) +
        %(</section></main>) +
        %(<footer><p>2026</p></footer>) +
        %(</div>)
      html.should eq(expected)
    end

    it "renders a full HTML page" do
      html = CrystalHTML.build {
        doctype
        html(lang: "en") {
          head {
            meta(charset: "utf-8")
            meta(name: "viewport", content: "width=device-width, initial-scale=1.0")
            title "My App"
            link(rel: "stylesheet", href: "/styles.css")
          }
          body(class: "dark") {
            div(id: "root") {
              h1 "Hello, Crystal!"
              p(class: "lead") { text "A modern HTML DSL." }
              input(type: "text", placeholder: "Search...")
            }
            script(src: "/app.js") { }
          }
        }
      }

      html.should contain("<!DOCTYPE html>")
      html.should contain(%(<html lang="en">))
      html.should contain(%(<meta charset="utf-8">))
      html.should contain(%(<title>My App</title>))
      html.should contain(%(<link rel="stylesheet" href="/styles.css">))
      html.should contain(%(<body class="dark">))
      html.should contain(%(<h1>Hello, Crystal!</h1>))
      html.should contain(%(<input type="text" placeholder="Search...">))
      html.should contain(%(<script src="/app.js"></script>))
    end
  end

  describe "boolean attributes" do
    it "renders boolean true as attribute name only" do
      html = CrystalHTML.build {
        input(type: "checkbox", checked: true)
      }
      html.should eq(%(<input type="checkbox" checked>))
    end

    it "omits boolean false attributes" do
      html = CrystalHTML.build {
        input(type: "text", disabled: false)
      }
      html.should eq(%(<input type="text">))
    end

    it "renders multiple boolean attributes" do
      html = CrystalHTML.build {
        input(type: "text", required: true, disabled: true, autofocus: true)
      }
      html.should eq(%(<input type="text" required disabled autofocus>))
    end

    it "mixes boolean and string attributes" do
      html = CrystalHTML.build {
        select_tag(name: "country", required: true, multiple: true) {
          option("Turkey", value: "tr", selected: true)
          option("Japan", value: "jp", selected: false)
        }
      }
      html.should eq(%(<select name="country" required multiple><option value="tr" selected>Turkey</option><option value="jp">Japan</option></select>))
    end

    it "renders boolean on standard tags" do
      html = CrystalHTML.build {
        details(open: true) {
          summary "Click me"
          p "Hidden content"
        }
      }
      html.should eq(%(<details open><summary>Click me</summary><p>Hidden content</p></details>))
    end
  end

  describe "SafeString" do
    it "renders SafeString without escaping" do
      html = CrystalHTML.build {
        div {
          text CrystalHTML.safe("<em>trusted</em>")
        }
      }
      html.should eq("<div><em>trusted</em></div>")
    end

    it "escapes regular strings" do
      html = CrystalHTML.build {
        div {
          text "<em>untrusted</em>"
        }
      }
      html.should eq("<div>&lt;em&gt;untrusted&lt;/em&gt;</div>")
    end
  end

  describe "IO streaming" do
    it "writes directly to an IO" do
      io = IO::Memory.new
      CrystalHTML.build(io) {
        div {
          p "Streamed"
        }
      }
      io.to_s.should eq("<div><p>Streamed</p></div>")
    end

    it "returns nil when streaming to IO" do
      io = IO::Memory.new
      result = CrystalHTML.build(io) {
        p "Test"
      }
      result.should be_nil
    end
  end

  describe "pretty print" do
    it "renders indented HTML" do
      html = CrystalHTML.build(pretty: true) {
        div(class: "app") {
          h1 "Title"
          p "Content"
        }
      }
      html.should contain("\n")
      html.should contain("  ")
      html.should contain("<h1>Title</h1>")
      html.should contain("<p>Content</p>")
    end

    it "renders doctype with newline in pretty mode" do
      html = CrystalHTML.build(pretty: true) {
        doctype
        html {
          body {
            p "Hello"
          }
        }
      }
      html.should start_with("<!DOCTYPE html>\n")
    end

    it "uses custom indent size" do
      html = CrystalHTML.build(pretty: true, indent: 4) {
        div {
          p "Hello"
        }
      }
      html.should contain("    <p>Hello</p>")
    end

    it "pretty prints with IO streaming" do
      io = IO::Memory.new
      CrystalHTML.build(io, pretty: true) {
        div {
          p "Streamed"
        }
      }
      io.to_s.should contain("\n")
    end
  end

  describe "conditional rendering" do
    it "renders content when condition is true" do
      html = CrystalHTML.build {
        div {
          render_if(true) { p "Visible" }
        }
      }
      html.should eq("<div><p>Visible</p></div>")
    end

    it "does not render content when condition is false" do
      html = CrystalHTML.build {
        div {
          render_if(false) { p "Hidden" }
        }
      }
      html.should eq("<div></div>")
    end

    it "renders content with render_unless when condition is false" do
      html = CrystalHTML.build {
        div {
          render_unless(false) { p "Shown" }
        }
      }
      html.should eq("<div><p>Shown</p></div>")
    end

    it "does not render content with render_unless when condition is true" do
      html = CrystalHTML.build {
        div {
          render_unless(true) { p "Hidden" }
        }
      }
      html.should eq("<div></div>")
    end
  end

  describe "collection iteration" do
    it "iterates using native Crystal .each" do
      items = ["Apple", "Banana", "Cherry"]
      html = CrystalHTML.build {
        ul {
          items.each do |item|
            li item
          end
        }
      }
      html.should eq("<ul><li>Apple</li><li>Banana</li><li>Cherry</li></ul>")
    end

    it "works with empty collections" do
      items = [] of String
      html = CrystalHTML.build {
        ul {
          items.each do |item|
            li item
          end
        }
      }
      html.should eq("<ul></ul>")
    end
  end

  describe "fragment" do
    it "renders multiple elements without a wrapper" do
      html = CrystalHTML.build {
        fragment {
          h1 "Title"
          p "Paragraph"
        }
      }
      html.should eq("<h1>Title</h1><p>Paragraph</p>")
    end
  end

  describe "capture" do
    it "captures block output as a string" do
      html = CrystalHTML.build {
        captured = capture {
          li "Item 1"
          li "Item 2"
        }
        ul { raw captured }
      }
      html.should eq("<ul><li>Item 1</li><li>Item 2</li></ul>")
    end

    it "does not affect the main output" do
      html = CrystalHTML.build {
        p "Before"
        captured = capture {
          span "Captured"
        }
        p "After"
        div { raw captured }
      }
      html.should eq("<p>Before</p><p>After</p><div><span>Captured</span></div>")
    end
  end

  describe "component pattern" do
    it "works with inherited builder" do
      page = TestComponents::Page.new
      page.render
      html = page.to_s
      html.should contain(%(<nav class="nav">))
      html.should contain(%(<a href="/">Home</a>))
      html.should contain(%(<div class="card">))
      html.should contain("<h3>Test Card</h3>")
      html.should contain("<p>Card content</p>")
    end
  end
end

module TestComponents
  class Page < CrystalHTML::Builder
    def navbar(links : Array(Tuple(String, String)))
      nav(class: "nav") {
        links.each do |label, url|
          a(label, href: url)
        end
      }
    end

    def card(title : String, &)
      div(class: "card") {
        h3 title
        div(class: "card-body") { with self yield self }
      }
    end

    def render
      navbar([{"Home", "/"}, {"About", "/about"}])
      card("Test Card") {
        p "Card content"
      }
    end
  end
end
