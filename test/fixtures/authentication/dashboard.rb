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

    private

    def text(body) = [200, { "content-type" => "text/plain" }, [body]]
  end
end
