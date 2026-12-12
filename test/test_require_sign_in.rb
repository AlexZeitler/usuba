# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestRequireSignIn < Minitest::Test
  INNER = ->(_env) { [200, { "content-type" => "text/plain" }, ["secret"]] }
  ALICE = Usuba::Principal.new(id: "u-1", email: "alice@example.com")

  def test_redirects_guests_to_sign_in
    response = request

    assert_equal 303, response.status
    assert_equal "/sign-in", response.location
  end

  def test_passes_signed_in_users_through
    assert_equal "secret", request(principal: ALICE).body
  end

  private

  def request(principal: nil)
    Rack::MockRequest.new(stack(principal)).get("/", "rack.session" => {})
  end

  def stack(principal)
    guarded = Usuba::RequireSignIn.new(INNER)
    Rack::Builder.new do
      use(Warden::Manager) { |manager| Usuba::Authentication.configure(manager, sign_in_path: "/sign-in") }
      run lambda { |env|
        env["warden"].set_user(principal, store: false) if principal
        guarded.call(env)
      }
    end
  end
end
