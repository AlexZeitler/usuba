# frozen_string_literal: true

module Tally
  class Counted < Usuba::Event; end

  # Remembers the ids of the events it has seen.
  class Projection
    def self.subscribes_to = [Counted]

    def self.seen = (@seen ||= [])

    def reset
      self.class.seen.clear
    end

    def call(event)
      self.class.seen << event.event_id
    end
  end
end
