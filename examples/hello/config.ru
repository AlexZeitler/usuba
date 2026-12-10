# frozen_string_literal: true

require "usuba"

I18n.load_path += Dir[File.join(__dir__, "config/locales/*.yml")]
I18n.default_locale = :de

event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)

run Usuba::App.new(slices: File.join(__dir__, "contexts"), event_store:)
