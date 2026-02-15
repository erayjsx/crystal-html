require "html"

module CrystalHTML
  VERSION = "0.1.0"

  VOID_TAGS = %w(area base br col embed hr img input link meta param source track wbr)

  STANDARD_TAGS = %w(
    a abbr address article aside audio b bdi bdo blockquote body button canvas
    caption cite code colgroup data datalist dd del details dfn dialog div dl dt
    em fieldset figcaption figure footer form h1 h2 h3 h4 h5 h6 head header
    hgroup html i iframe ins kbd label legend li main map mark menu meter nav
    noscript object ol optgroup option output p picture pre progress q rp rt
    ruby s samp script search section slot small span strong style sub
    summary sup table tbody td template textarea tfoot th thead time title tr
    u ul var video
  )

  BOOLEAN_ATTRS = %w(
    allowfullscreen async autofocus autoplay checked controls default
    defer disabled formnovalidate hidden inert ismap itemscope loop
    multiple muted nomodule novalidate open playsinline readonly
    required reversed selected
  )

  struct SafeString
    getter value : String

    def initialize(@value : String)
    end

    def to_s : String
      @value
    end

    def to_s(io : IO) : Nil
      io << @value
    end
  end

  def self.safe(value : String) : SafeString
    SafeString.new(value)
  end

  def self.escape(value : String) : String
    HTML.escape(value)
  end

  def self.build(pretty : Bool = false, indent : Int32 = 2, &) : String
    builder = Builder.new(pretty: pretty, indent_size: indent)
    with builder yield builder
    builder.to_s
  end

  def self.build(io : IO, pretty : Bool = false, indent : Int32 = 2, &) : Nil
    builder = Builder.new(io: io, pretty: pretty, indent_size: indent)
    with builder yield builder
    nil
  end

  class Builder
    @io : IO
    @own_buffer : Bool
    @pretty : Bool
    @indent_size : Int32
    @depth : Int32

    def initialize(*, pretty : Bool = false, indent_size : Int32 = 2)
      @io = String::Builder.new
      @own_buffer = true
      @pretty = pretty
      @indent_size = indent_size
      @depth = 0
    end

    def initialize(*, io : IO, pretty : Bool = false, indent_size : Int32 = 2)
      @io = io
      @own_buffer = false
      @pretty = pretty
      @indent_size = indent_size
      @depth = 0
    end

    def to_s : String
      if @own_buffer
        @io.as(String::Builder).to_s
      else
        ""
      end
    end

    def to_s(io : IO) : Nil
      io << to_s
    end

    def text(content : String) : Nil
      @io << CrystalHTML.escape(content)
    end

    def text(content : SafeString) : Nil
      @io << content.value
    end

    def raw(content : String) : Nil
      @io << content
    end

    def comment(content : String) : Nil
      newline_indent
      @io << "<!-- "
      @io << CrystalHTML.escape(content)
      @io << " -->"
    end

    def doctype : Nil
      @io << "<!DOCTYPE html>"
      newline if @pretty
    end

    def fragment(&) : Nil
      with self yield self
    end

    def capture(&) : String
      old_io = @io
      capture_buffer = String::Builder.new
      @io = capture_buffer
      with self yield self
      @io = old_io
      capture_buffer.to_s
    end

    def render_if(condition : Bool, &) : Nil
      if condition
        with self yield self
      end
    end

    def render_unless(condition : Bool, &) : Nil
      unless condition
        with self yield self
      end
    end

    private def newline : Nil
      @io << "\n"
    end

    private def newline_indent : Nil
      return unless @pretty
      @io << "\n"
      (@depth * @indent_size).times { @io << " " }
    end

    private def render_attr_key(key : String) : Nil
      @io << " "
      @io << key
    end

    private def render_attr_value(key : String, value : String) : Nil
      @io << " "
      @io << key
      @io << "=\""
      @io << CrystalHTML.escape(value)
      @io << "\""
    end

    private def render_attrs(attrs : Hash(String, String)) : Nil
      attrs.each do |key, value|
        render_attr_value(key, value)
      end
    end

    private def render_named_attr(key : Symbol, value) : Nil
      name = key.to_s.gsub('_', '-')
      case value
      when Bool
        render_attr_key(name) if value
      when String
        render_attr_value(name, value)
      else
        render_attr_value(name, value.to_s)
      end
    end

    private def render_attrs(**attrs) : Nil
      attrs.each do |key, value|
        render_named_attr(key, value)
      end
    end

    {% for tag in VOID_TAGS %}
      def {{tag.id}}(attrs : Hash(String, String)) : Nil
        newline_indent
        @io << "<{{tag.id}}"
        render_attrs(attrs)
        @io << ">"
      end

      def {{tag.id}}(**attrs) : Nil
        newline_indent
        @io << "<{{tag.id}}"
        render_attrs(**attrs) unless attrs.empty?
        @io << ">"
      end
    {% end %}

    {% for tag in STANDARD_TAGS %}
      def {{tag.id}}(attrs : Hash(String, String), &) : Nil
        newline_indent
        @io << "<{{tag.id}}"
        render_attrs(attrs)
        @io << ">"
        @depth += 1
        with self yield self
        @depth -= 1
        newline_indent
        @io << "</{{tag.id}}>"
      end

      def {{tag.id}}(**attrs, &) : Nil
        newline_indent
        @io << "<{{tag.id}}"
        render_attrs(**attrs) unless attrs.empty?
        @io << ">"
        @depth += 1
        with self yield self
        @depth -= 1
        newline_indent
        @io << "</{{tag.id}}>"
      end

      def {{tag.id}}(content : String, **attrs) : Nil
        newline_indent
        @io << "<{{tag.id}}"
        render_attrs(**attrs) unless attrs.empty?
        @io << ">"
        @io << CrystalHTML.escape(content)
        @io << "</{{tag.id}}>"
      end

      def {{tag.id}}(content : String, attrs : Hash(String, String)) : Nil
        newline_indent
        @io << "<{{tag.id}}"
        render_attrs(attrs)
        @io << ">"
        @io << CrystalHTML.escape(content)
        @io << "</{{tag.id}}>"
      end
    {% end %}

    def select_tag(attrs : Hash(String, String), &) : Nil
      newline_indent
      @io << "<select"
      render_attrs(attrs)
      @io << ">"
      @depth += 1
      with self yield self
      @depth -= 1
      newline_indent
      @io << "</select>"
    end

    def select_tag(**attrs, &) : Nil
      newline_indent
      @io << "<select"
      render_attrs(**attrs) unless attrs.empty?
      @io << ">"
      @depth += 1
      with self yield self
      @depth -= 1
      newline_indent
      @io << "</select>"
    end

    def select_tag(content : String, **attrs) : Nil
      newline_indent
      @io << "<select"
      render_attrs(**attrs) unless attrs.empty?
      @io << ">"
      @io << CrystalHTML.escape(content)
      @io << "</select>"
    end

    def select_tag(content : String, attrs : Hash(String, String)) : Nil
      newline_indent
      @io << "<select"
      render_attrs(attrs)
      @io << ">"
      @io << CrystalHTML.escape(content)
      @io << "</select>"
    end
  end
end
