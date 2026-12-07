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

  def test_routes_request_to_slice_in_context_feature_folder
    app = Usuba::App.new(slices: File.join(FIXTURES, "contexts"))
    response = Rack::MockRequest.new(app).get("/quotes/new")

    assert_equal 200, response.status
    assert_equal "New quote", response.body
  end

  def test_feature_folders_do_not_appear_in_namespace
    Usuba::App.new(slices: File.join(FIXTURES, "contexts"))

    assert defined?(Sales::CreateQuote::Endpoint)
  end
end
