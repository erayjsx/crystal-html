require "../src/crystal-html"

html = CrystalHTML.build {
  doctype
  html(lang: "en") {
    head {
      meta(charset: "utf-8")
      meta(name: "viewport", content: "width=device-width, initial-scale=1.0")
      title "Crystal HTML - Basic Example"
    }
    body {
      h1 "Hello, Crystal!"
      p "This is a basic example of CrystalHTML DSL."
    }
  }
}

puts html
puts "\n--- Pretty Print ---\n"

pretty = CrystalHTML.build(pretty: true) {
  doctype
  html(lang: "en") {
    head {
      meta(charset: "utf-8")
      title "Pretty Print Example"
    }
    body {
      h1 "Hello, Crystal!"
      p "Indented HTML output."
    }
  }
}

puts pretty
