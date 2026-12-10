# frozen_string_literal: true

require "usuba"

event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)

run Usuba::App.new(slices: File.join(__dir__, "contexts"), event_store:)
