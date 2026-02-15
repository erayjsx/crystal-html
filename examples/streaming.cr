require "../src/crystal-html"

puts "--- IO Streaming (writes directly to STDOUT) ---"

CrystalHTML.build(STDOUT, pretty: true) {
  doctype
  html(lang: "en") {
    head {
      meta(charset: "utf-8")
      title "Streaming Example"
    }
    body {
      h1 "Streamed to STDOUT"
      p "No intermediate String allocation."

      ul {
        10.times do |i|
          li "Item #{i + 1}"
        end
      }
    }
  }
}

puts "\n\n--- Capture & Reuse Pattern ---"

html = CrystalHTML.build(pretty: true) {
  sidebar = capture {
    nav(class: "sidebar") {
      a("Dashboard", href: "/dashboard")
      a("Settings", href: "/settings")
      a("Logout", href: "/logout")
    }
  }

  doctype
  html {
    body {
      div(class: "layout") {
        raw sidebar
        main {
          h1 "Dashboard"
          p "Main content area."
        }
        raw sidebar
      }
    }
  }
}

puts html
