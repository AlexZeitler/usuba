# frozen_string_literal: true

require "active_record"
require "json"
require "ruby_event_store/active_record"

module Usuba
  # Builds a Usuba app from its root directory by convention.
  class Application
    def initialize(root:, env: ENV.fetch("RACK_ENV", "development"))
      @root = root
      @env = env
    end

    def build(**dependencies)
      load_translations
      dependencies[:event_store] ||= default_event_store
      App.new(slices: File.join(@root, "contexts"), **dependencies)
    end

    private

    def load_translations
      I18n.load_path |= Dir[File.join(@root, "config", "locales", "*.yml")]
    end

    def default_event_store
      ActiveRecord::Base.establish_connection(database_url)
      RubyEventStore::Client.new(
        repository: RubyEventStore::ActiveRecord::EventRepository.new(serializer: JSON)
      )
    end

    def database_url
      ENV.fetch("DATABASE_URL") { "sqlite3:#{File.join(@root, "db", "#{@env}.sqlite3")}" }
    end
  end
end
