# frozen_string_literal: true

require_relative "slice_loader"

module Usuba
  # Rack entry point for a Usuba application.
  class App
    def initialize(slices: nil)
      @routes = {}
      SliceLoader.load(slices).each { |slice| register_slice(slice) } if slices
    end

    def get(path, handler)
      route("GET", path, handler)
    end

    def call(env)
      handler = @routes[[env["REQUEST_METHOD"], env["PATH_INFO"]]]
      handler ? handler.call(env) : not_found
    end

    private

    def route(method, path, handler)
      key = [method, path]
      raise DuplicateRouteError, "#{method} #{path} is already registered" if @routes.key?(key)

      @routes[key] = handler
    end

    def register_slice(slice)
      method, path = slice::Endpoint.route
      route(method, path, slice::Endpoint.new)
    end

    def not_found
      [404, { "content-type" => "text/plain" }, ["Not Found"]]
    end
  end
end
