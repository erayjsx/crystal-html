require "kemal"
require "../src/crystal-html"

def layout(title : String, &) : String
  content = CrystalHTML.build {
    with CrystalHTML::Builder.new yield CrystalHTML::Builder.new
  }

  CrystalHTML.build {
    doctype
    html(lang: "en") {
      head {
        meta(charset: "utf-8")
        meta(name: "viewport", content: "width=device-width, initial-scale=1.0")
        title title
        style {
          raw <<-CSS
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: system-ui, sans-serif; line-height: 1.6; padding: 2rem; }
            nav { display: flex; gap: 1rem; margin-bottom: 2rem; }
            nav a { text-decoration: none; color: #0066cc; }
            .container { max-width: 800px; margin: 0 auto; }
            .card { border: 1px solid #ddd; border-radius: 8px; padding: 1rem; margin: 1rem 0; }
          CSS
        }
      }
      body {
        div(class: "container") {
          nav {
            a("Home", href: "/")
            a("About", href: "/about")
          }
          raw content
        }
      }
    }
  }
end

get "/" do
  layout("Home") {
    h1 "Welcome"
    p "This is a Kemal app using CrystalHTML."

    div(class: "card") {
      h2 "Getting Started"
      p "CrystalHTML provides a clean DSL for generating HTML."
    }
  }
end

get "/about" do
  layout("About") {
    h1 "About"
    p "CrystalHTML is a macro-driven HTML DSL for Crystal."

    ul {
      li "Zero dependencies"
      li "XSS protection by default"
      li "Compile-time tag generation"
      li "Boolean attributes (checked, disabled, required)"
      li "Pretty print mode"
      li "IO streaming support"
    }
  }
end

Kemal.run
