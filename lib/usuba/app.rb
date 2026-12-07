# frozen_string_literal: true

require "zeitwerk"

module Usuba
  # Rack entry point for a Usuba application.
  class App
    def initialize(slices: nil)
      @routes = {}
      load_slices(slices) if slices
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
      @routes[[method, path]] = handler
    end

    def load_slices(dir)
      loader = Zeitwerk::Loader.new
      loader.push_dir(dir)
      loader.on_load do |_cpath, value, _abspath|
        register_slice(value) if value.const_defined?(:Endpoint, false)
      end
      loader.setup
      loader.eager_load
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
