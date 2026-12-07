# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestApp < Minitest::Test
  def setup
    @app = Usuba::App.new
    @app.get("/hello", ->(_env) { [200, { "content-type" => "text/plain" }, ["Hello"]] })
  end

  def test_routes_get_request_to_handler
    response = request.get("/hello")

    assert_equal 200, response.status
    assert_equal "Hello", response.body
  end

  def test_returns_404_for_unknown_path
    assert_equal 404, request.get("/unknown").status
  end

  def test_returns_404_for_wrong_method
    assert_equal 404, request.post("/hello").status
  end

  private

  def request = Rack::MockRequest.new(@app)
end
