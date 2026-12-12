# frozen_string_literal: true

module Echo
  # Returns the injected greeting.
  class Endpoint
    include Usuba::Endpoint

    get def echo_greeting(_env, greeting:)
      [200, { "content-type" => "text/plain" }, [greeting]]
    end
  end
end
