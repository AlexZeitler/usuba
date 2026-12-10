# frozen_string_literal: true

module Reminder
  # Works through an in-memory todo list; fails on "broken".
  class Processor
    def self.todos = (@todos ||= [])

    def self.done = (@done ||= [])

    def todos = self.class.todos.dup

    def call(todo, event_store:) # rubocop:disable Lint/UnusedMethodArgument
      raise "cannot process #{todo}" if todo == "broken"

      self.class.done << todo
    end
  end
end
