# frozen_string_literal: true

module Greeting
  # Responds with a greeting.
  class Endpoint
    include Usuba::Endpoint

    get def greet(_env)
      [200, { "content-type" => "text/plain" }, ["Hello from a slice"]]
    end
  end
end
