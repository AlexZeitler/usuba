# frozen_string_literal: true

require_relative "slice_loader"
require_relative "injector"

module Usuba
  # Rack entry point for a Usuba application.
  class App
    ACTIONS = %w[get post put patch delete].freeze

    def initialize(slices: nil, **dependencies)
      @routes = {}
      @projections = []
      @processors = []
      @dependencies = dependencies
      @injector = Injector.new(dependencies)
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

    def rebuild_projections
      @projections.each do |projection, handler|
        projection.reset
        event_store.read.of_type(projection.class.subscribes_to).each { |event| handler.call(event) }
      end
    end

    def run_processors
      @processors.each do |processor, handler|
        processor.todos.each do |todo|
          handler.call(todo)
        rescue StandardError => e
          warn "#{processor.class}: #{e.message}"
        end
      end
    end

    def event_store_browser
      require "ruby_event_store/browser/app"
      RubyEventStore::Browser::App.for(event_store_locator: -> { event_store })
    end

    private

    def event_store
      @dependencies.fetch(:event_store) { raise MissingDependencyError, "projections require event_store" }
    end

    def route(method, path, handler)
      actions = (@routes[path] ||= {})
      raise DuplicateRouteError, "#{method} #{path} is already registered" if actions.key?(method)

      actions[method] = handler
    end

    def register_slice(slice)
      register_endpoint(slice) if slice.const_defined?(:Endpoint, false)
      register_projection(slice) if slice.const_defined?(:Projection, false)
      register_processor(slice) if slice.const_defined?(:Processor, false)
    end

    def register_endpoint(slice)
      endpoint = slice::Endpoint.new
      path = path_for(slice)
      actions_for(slice::Endpoint).each do |name, verb|
        route(verb, path, @injector.for_request(endpoint.method(name)))
      end
    end

    def actions_for(endpoint_class)
      return endpoint_class.actions if endpoint_class.respond_to?(:actions)

      ACTIONS.filter_map { |action| [action.to_sym, action.upcase] if endpoint_class.method_defined?(action) }.to_h
    end

    def register_projection(slice)
      projection = slice::Projection.new
      handler = @injector.for_handler(projection.method(:call))
      event_store.subscribe(handler, to: slice::Projection.subscribes_to)
      @projections << [projection, handler]
    end

    def register_processor(slice)
      processor = slice::Processor.new
      @processors << [processor, @injector.for_handler(processor.method(:call))]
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
