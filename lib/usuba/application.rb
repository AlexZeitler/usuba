# frozen_string_literal: true

require "active_record"
require "json"
require "ruby_event_store/active_record"

module Usuba
  # Builds a Usuba app from its root directory by convention.
  class Application
    EVENT_DATA_TYPES = { "postgres" => "jsonb", "postgresql" => "jsonb", "sqlite3" => "binary" }.freeze

    attr_reader :root, :env

    def initialize(root:, env: ENV.fetch("RACK_ENV", "development"))
      @root = root
      @env = env
    end

    def build(**overrides)
      load_translations
      configured = dependencies.merge(overrides)
      configured[:event_store] ||= event_store
      App.new(slices: File.join(@root, "contexts"), **configured)
    end

    def dependencies
      @dependencies ||= load_dependencies
    end

    def event_store
      @event_store ||= build_event_store
    end

    def database_url
      ENV.fetch("DATABASE_URL") { "sqlite3:#{File.join(@root, "db", "#{@env}.sqlite3")}" }
    end

    def event_data_type
      EVENT_DATA_TYPES.fetch(database_url[/\A[^:]+/], "json")
    end

    def migrations_paths
      [File.join(@root, "db", "migrate"), *Dir[File.join(@root, "contexts", "**", "migrate")]]
    end

    private

    def load_dependencies
      path = File.join(@root, "config", "dependencies.rb")
      File.exist?(path) ? TOPLEVEL_BINDING.eval(File.read(path), path, 1) : {}
    end

    def load_translations
      I18n.load_path |= Dir[File.join(@root, "config", "locales", "*.yml")]
    end

    def build_event_store
      ActiveRecord::Base.establish_connection(database_url)
      RubyEventStore::Client.new(
        repository: RubyEventStore::ActiveRecord::EventRepository.new(serializer: event_serializer)
      )
    end

    def event_serializer
      event_data_type == "binary" ? JSON : RubyEventStore::NULL
    end
  end
end
