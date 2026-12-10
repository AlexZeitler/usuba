# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestRendering < Minitest::Test
  SLICES = File.expand_path("fixtures/rendering", __dir__)

  def test_escapes_html_by_default
    body = client.get("/escaping?name=%3Cscript%3E").body

    assert_includes body, "<p>&lt;script&gt;</p>"
  end

  def test_outputs_raw_html_with_double_equals
    body = client.get("/escaping?name=x").body

    assert_includes body, "<b>raw</b>"
  end

  private

  def client = Rack::MockRequest.new(Usuba::App.new(slices: SLICES))
end
