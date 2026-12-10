# frozen_string_literal: true

require "test_helper"

class TestProcessors < Minitest::Test
  SLICES = File.expand_path("fixtures/processors", __dir__)

  def setup
    event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
    @app = Usuba::App.new(slices: SLICES, event_store:)
    Reminder::Processor.todos.replace(%w[a broken b])
    Reminder::Processor.done.clear
  end

  def test_processes_each_todo_and_skips_failures
    capture_io { @app.run_processors }

    assert_equal %w[a b], Reminder::Processor.done
  end

  def test_reports_failing_todo
    _out, err = capture_io { @app.run_processors }

    assert_includes err, "cannot process broken"
  end
end
