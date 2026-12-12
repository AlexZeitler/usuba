# frozen_string_literal: true

module Escaping
  # Echoes the name query parameter into its view.
  class Endpoint
    include Usuba::Endpoint

    get def echo_name(env)
      render(name: Rack::Request.new(env).params["name"])
    end

    post def show_invalid(_env)
      render(status: 422, name: "invalid")
    end
  end
end
