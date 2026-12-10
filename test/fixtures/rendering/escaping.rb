# frozen_string_literal: true

module Escaping
  # Echoes the name query parameter into its view.
  class Endpoint
    include Usuba::Rendering

    def get(env)
      render(name: Rack::Request.new(env).params["name"])
    end

    def post(_env)
      render(status: 422, name: "invalid")
    end
  end
end
