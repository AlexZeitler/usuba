# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestSliceDiscovery < Minitest::Test
  SLICES_DIR = File.expand_path("fixtures/slices", __dir__)

  def test_routes_request_to_discovered_slice
    app = Usuba::App.new(slices: SLICES_DIR)
    response = Rack::MockRequest.new(app).get("/greeting")

    assert_equal 200, response.status
    assert_equal "Hello from a slice", response.body
  end
end
