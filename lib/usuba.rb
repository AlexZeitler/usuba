# frozen_string_literal: true

module Usuba
  # Rack entry point for a Usuba application.
  class App
    def initialize
      @routes = {}
    end

    def get(path, handler)
      @routes[["GET", path]] = handler
    end

    def call(env)
      handler = @routes[[env["REQUEST_METHOD"], env["PATH_INFO"]]]
      handler ? handler.call(env) : not_found
    end

    private

    def not_found
      [404, { "content-type" => "text/plain" }, ["Not Found"]]
    end
  end
end
