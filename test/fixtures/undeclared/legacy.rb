# frozen_string_literal: true

module Legacy
  # Defines a get method without declaring it as an action.
  class Endpoint
    def get(_env) = [200, { "content-type" => "text/plain" }, ["should not be routed"]]
  end
end
