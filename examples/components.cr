require "../src/crystal-html"

class MyPage < CrystalHTML::Builder
  def navbar(brand : String, links : Array(Tuple(String, String)))
    nav(class: "navbar") {
      a(brand, href: "/", class: "brand")
      ul(class: "nav-links") {
        links.each do |label, url|
          li { a(label, href: url) }
        end
      }
    }
  end

  def card(title : String, &)
    div(class: "card") {
      div(class: "card-header") { h3 title }
      div(class: "card-body") { with self yield self }
    }
  end

  def alert(message : String, type : String = "info")
    div(class: "alert alert-#{type}", role: "alert") {
      text message
    }
  end

  def build_page(is_admin : Bool = false)
    doctype
    html(lang: "en") {
      head {
        meta(charset: "utf-8")
        title "Components Example"
      }
      body {
        navbar("MySite", [{"Home", "/"}, {"About", "/about"}, {"Contact", "/contact"}])

        div(class: "container") {
          alert("Welcome to CrystalHTML!", "success")

          render_if(is_admin) {
            div(class: "admin-panel") {
              h2 "Admin Panel"
              p "Only visible to admins."
            }
          }

          div(class: "grid") {
            card("First Card") {
              p "This is the first card content."
            }
            card("Second Card") {
              p "This is the second card content."
              a("Learn more", href: "#", class: "btn")
            }
          }

          h3 "Form Example"
          form(action: "/submit", method: "post") {
            input(type: "text", name: "username", placeholder: "Username", required: true, autofocus: true)
            input(type: "email", name: "email", placeholder: "Email", required: true)
            select_tag(name: "role") {
              option("User", value: "user", selected: true)
              option("Admin", value: "admin")
            }
            input(type: "checkbox", name: "terms", required: true)
            label "I agree to the terms"
            button("Submit", type: "submit", disabled: false)
          }
        }

        footer(class: "footer") {
          p "Built with CrystalHTML"
        }
      }
    }
  end
end

page = MyPage.new
page.build_page(is_admin: true)
puts page.to_s
