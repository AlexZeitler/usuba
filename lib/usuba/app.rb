# frozen_string_literal: true

require_relative "slice_loader"

module Usuba
  # Rack entry point for a Usuba application.
  class App
    ACTIONS = %w[get post put patch delete].freeze

    def initialize(slices: nil)
      @routes = {}
      SliceLoader.load(slices).each { |slice| register_slice(slice) } if slices
    end

    def get(path, handler)
      route("GET", path, handler)
    end

    def call(env)
      actions = @routes[env["PATH_INFO"]]
      return not_found unless actions

      handler = actions[env["REQUEST_METHOD"]]
      handler ? handler.call(env) : method_not_allowed
    end

    private

    def route(method, path, handler)
      actions = (@routes[path] ||= {})
      raise DuplicateRouteError, "#{method} #{path} is already registered" if actions.key?(method)

      actions[method] = handler
    end

    def register_slice(slice)
      endpoint = slice::Endpoint.new
      path = path_for(slice)
      ACTIONS.each do |action|
        route(action.upcase, path, endpoint.method(action)) if endpoint.respond_to?(action)
      end
    end

    def path_for(slice)
      segments = slice.name.split("::").map { |name| name.gsub(/([a-z\d])([A-Z])/, '\1-\2').downcase }
      "/#{segments.join("/")}"
    end

    def not_found
      [404, { "content-type" => "text/plain" }, ["Not Found"]]
    end

    def method_not_allowed
      [405, { "content-type" => "text/plain" }, ["Method Not Allowed"]]
    end
  end
end
