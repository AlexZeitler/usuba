# frozen_string_literal: true

module Greeting
  # Responds with a greeting.
  class Endpoint
    def self.route = ["GET", "/greeting"]

    def call(_env)
      [200, { "content-type" => "text/plain" }, ["Hello from a slice"]]
    end
  end
end
