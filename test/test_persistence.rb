# frozen_string_literal: true

require "test_helper"

module PersistenceFixtures
  class QuoteCreated < Usuba::Event
    attribute :quote_id, Usuba::Types::String
    attribute :amount, Usuba::Types::Coercible::Decimal
  end
end

class TestPersistence < Minitest::Test
  include PersistenceFixtures

  DATABASE_URL = ENV.fetch("DATABASE_URL", "sqlite3::memory:")

  def setup
    @previous_url = ENV.fetch("DATABASE_URL", nil)
    ENV["DATABASE_URL"] = DATABASE_URL
    application = Usuba::Application.new(root: __dir__)
    @event_store = application.event_store
    create_event_store_tables(application.event_data_type.to_sym)
  end

  def teardown
    ENV["DATABASE_URL"] = @previous_url
  end

  def test_round_trips_typed_event_data
    publish_quote

    event = @event_store.read.stream("Quote$q-1").first

    assert_instance_of QuoteCreated, event
    assert_equal BigDecimal("100.5"), event.amount
  end

  def test_stores_event_data_as_json_object
    publish_quote

    raw = ActiveRecord::Base.connection.select_value("SELECT data FROM event_store_events")

    assert_kind_of Hash, JSON.parse(raw)
  end

  private

  def publish_quote
    @event_store.publish(QuoteCreated.new(data: { quote_id: "q-1", amount: "100.5" }), stream_name: "Quote$q-1")
  end

  def create_event_store_tables(data_type)
    ActiveRecord::Schema.verbose = false
    create_events_table(data_type)
    create_streams_table
  end

  def create_events_table(data_type)
    ActiveRecord::Schema.define do
      create_table :event_store_events, force: :cascade do |t|
        t.string :event_id, limit: 36, null: false, index: { unique: true }
        t.string :event_type, null: false
        t.column :metadata, data_type
        t.column :data, data_type, null: false
        t.datetime :created_at, null: false
        t.datetime :valid_at
      end
    end
  end

  def create_streams_table
    ActiveRecord::Schema.define do
      create_table :event_store_events_in_streams, force: :cascade do |t|
        t.string :stream, null: false
        t.integer :position
        t.string :event_id, limit: 36, null: false
        t.datetime :created_at, null: false
        t.index %i[stream position], unique: true
        t.index %i[stream event_id], unique: true
      end
    end
  end
end
