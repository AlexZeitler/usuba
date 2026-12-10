# frozen_string_literal: true

module Echo
  # Returns the injected greeting.
  class Endpoint
    def get(_env, greeting:)
      [200, { "content-type" => "text/plain" }, [greeting]]
    end
  end
end
