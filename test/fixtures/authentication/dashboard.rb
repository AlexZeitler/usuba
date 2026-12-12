# frozen_string_literal: true

module Dashboard
  # Greets the signed-in user; posting requires a sign-in.
  class Endpoint
    include Usuba::Endpoint

    get def show_dashboard(_env, principal: nil)
      text(principal ? "Hello #{principal.email}" : "Hello guest")
    end

    post def submit_dashboard(_env, principal:)
      text("Posted as #{principal.id}")
    end

    put def show_csrf_token(_env, csrf_token:)
      text(csrf_token)
    end

    private

    def text(body) = [200, { "content-type" => "text/plain" }, [body]]
  end
end
