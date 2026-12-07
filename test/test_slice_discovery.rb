# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestSliceDiscovery < Minitest::Test
  FIXTURES = File.expand_path("fixtures", __dir__)

  def test_routes_request_to_discovered_slice
    app = Usuba::App.new(slices: File.join(FIXTURES, "slices"))
    response = Rack::MockRequest.new(app).get("/greeting")

    assert_equal 200, response.status
    assert_equal "Hello from a slice", response.body
  end

  def test_renders_view_next_to_slice
    app = Usuba::App.new(slices: File.join(FIXTURES, "contexts"))
    response = Rack::MockRequest.new(app).get("/quotes/new")

    assert_equal 200, response.status
    assert_equal "text/html", response.content_type
    assert_includes response.body, "<h1>New quote</h1>"
  end

  def test_feature_folders_do_not_appear_in_namespace
    Usuba::App.new(slices: File.join(FIXTURES, "contexts"))

    assert defined?(Sales::CreateQuote::Endpoint)
  end
end
