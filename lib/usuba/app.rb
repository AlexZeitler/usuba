# frozen_string_literal: true

require_relative "slice_loader"

module Usuba
  # Rack entry point for a Usuba application.
  class App
    ACTIONS = %w[get post put patch delete].freeze

    def initialize(slices: nil, **dependencies)
      @routes = {}
      @dependencies = dependencies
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
      register_endpoint(slice) if slice.const_defined?(:Endpoint, false)
      register_projection(slice) if slice.const_defined?(:Projection, false)
    end

    def register_endpoint(slice)
      endpoint = slice::Endpoint.new
      path = path_for(slice)
      ACTIONS.each do |action|
        route(action.upcase, path, inject(endpoint.method(action))) if endpoint.respond_to?(action)
      end
    end

    def register_projection(slice)
      projection = slice::Projection
      event_store = @dependencies.fetch(:event_store) do
        raise MissingDependencyError, "#{projection} requires event_store"
      end
      event_store.subscribe(inject(projection.new.method(:call)), to: projection.subscribes_to)
    end

    def inject(action)
      names = action.parameters.filter_map { |type, name| name if type == :keyreq }
      missing = names - @dependencies.keys
      raise MissingDependencyError, "#{action.owner}##{action.name} requires #{missing.join(", ")}" if missing.any?

      injected = @dependencies.slice(*names)
      ->(input) { action.call(input, **injected) }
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
