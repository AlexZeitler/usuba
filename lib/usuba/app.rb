# frozen_string_literal: true

module Usuba
  # Rack entry point for a Usuba application.
  class App
    def call(_env)
      [200, { "content-type" => "text/plain" }, ["Hello from Usuba"]]
    end
  end
end
