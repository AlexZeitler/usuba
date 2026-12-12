# frozen_string_literal: true

module Dashboard
  # Greets the signed-in user; posting requires a sign-in.
  class Endpoint
    def get(_env, principal: nil)
      text(principal ? "Hello #{principal.email}" : "Hello guest")
    end

    def post(_env, principal:)
      text("Posted as #{principal.id}")
    end

    def put(_env, csrf_token:)
      text(csrf_token)
    end

    def test_injects_csrf_token_stored_in_session
      session = {}
      response = Rack::MockRequest.new(Usuba::App.new(slices: SLICES)).put("/dashboard", "rack.session" => session)

      refute_empty response.body
      assert session.key?(:csrf)
    end

    private

    def text(body) = [200, { "content-type" => "text/plain" }, [body]]
  end
end
