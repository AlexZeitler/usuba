# frozen_string_literal: true

require "active_record"
require "ruby_event_store/active_record"
require "usuba"

ActiveRecord::Base.establish_connection(
  ENV.fetch("DATABASE_URL") { "sqlite3:#{File.join(__dir__, "db", "development.sqlite3")}" }
)

I18n.load_path += Dir[File.join(__dir__, "config/locales/*.yml")]
I18n.default_locale = :de

event_store = RubyEventStore::Client.new(
  repository: RubyEventStore::ActiveRecord::EventRepository.new(serializer: JSON)
)

run Usuba::App.new(slices: File.join(__dir__, "contexts"), event_store:)
