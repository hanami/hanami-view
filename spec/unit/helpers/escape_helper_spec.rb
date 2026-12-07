# frozen_string_literal: true

RSpec.describe Hanami::View::Helpers::EscapeHelper do
  subject(:obj) {
    Class.new {
      include Hanami::View::Helpers::EscapeHelper
    }.new
  }

  def h(&block)
    obj.instance_eval(&block)
  end

  # See escape_hepler/escape_html_spec.rb for complete tests
  describe "#escape_html" do
    it "escapes HTML" do
      expect(h { escape_html("<script>") }).to eq "&lt;script&gt;"
    end

    it "is aliased as h" do
      expect(h { h("<script>") }).to eq "&lt;script&gt;"
    end
  end

  describe "#escape_join" do
    def escape_join(...)
      described_class.escape_join(...)
    end

    it "escapes and joins an array of strings" do
      expect(escape_join(["<script>", "<script>"], " ")).to eq %(&lt;script&gt; &lt;script&gt;)
    end

    it "escapes the separator" do
      expect(escape_join(["a", "a"], " > ")).to eq %(a &gt; a)
    end

    it "flattens the given array" do
      expect(escape_join(["<script>", ["<script>"]], " ")).to eq %(&lt;script&gt; &lt;script&gt;)
    end

    it "does not escape HTML safe strings or separators" do
      expect(escape_join([">".html_safe, ">".html_safe], " & ".html_safe)).to eq "> & >"
    end

    it "returns an HTML safe string" do
      expect(escape_join(["<script>", "<script>"], " ")).to be_html_safe
    end
  end

  # See escape_hepler/sanitize_url_spec.rb for complete tests
  describe "#sanitize_url" do
    it "sanitizes the given URL" do
      expect(h { sanitize_url("javascript:alert(1);") }).to eq ""
    end
  end

  describe "#unsafe_link_url?" do
    def unsafe_link_url?(...)
      described_class.unsafe_link_url?(...)
    end

    it "returns true for javascript: and data: URLs" do
      expect(unsafe_link_url?("javascript:alert(1)")).to be true
      expect(unsafe_link_url?("data:text/html,<script>alert(1)</script>")).to be true
    end

    it "finds the scheme the way a browser does" do
      expect(unsafe_link_url?("JavaScript:alert(1)")).to be true
      expect(unsafe_link_url?(" \u0000javascript:alert(1)")).to be true
      expect(unsafe_link_url?("java\tscr\nipt\r:alert(1)")).to be true
    end

    it "returns false for other URLs" do
      expect(unsafe_link_url?("/books")).to be false
      expect(unsafe_link_url?("https://example.com")).to be false
      expect(unsafe_link_url?("tel:+15555550100")).to be false
      expect(unsafe_link_url?("javascript%3Aalert(1)")).to be false
      expect(unsafe_link_url?("")).to be false
    end

    it "accepts non-string URLs" do
      expect(unsafe_link_url?(URI("https://example.com"))).to be false
    end
  end

  describe "#escape_xml_name" do
    def escape_xml_name(...)
      described_class.escape_xml_name(...)
    end

    let(:dangerous_chars) { "&<>\"' %*+,/;=^|" }

    it "replaces unsafe XML name characters with underscores" do
      expect(escape_xml_name("safe#{dangerous_chars}safe")).to eq "safe_______________safe"
    end

    it "replaces blank strings with an empty string" do
      expect(escape_xml_name("  ")).to eq ""
    end

    it "does not mark the string as HTML safe" do
      expect(escape_xml_name("name")).not_to be_html_safe
    end
  end

  describe "#raw" do
    it "returns an HTML safe string" do
      expect(h { raw("<script>") }).to eq("<script>").and be_html_safe
    end
  end
end
