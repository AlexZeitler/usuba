# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestApplication < Minitest::Test
  ROOT = File.expand_path("fixtures/application", __dir__)

  def test_serves_slices_and_translations_from_root
    app = Usuba.application(root: ROOT, event_store: in_memory_event_store)
    response = Rack::MockRequest.new(app).get("/ops/health-check")

    assert_equal 200, response.status
    assert_equal "All systems go", response.body
  end

  def test_provides_event_store_by_default
    app = with_env("DATABASE_URL" => nil) { Usuba.application(root: ROOT) }

    assert_equal "All systems go", Rack::MockRequest.new(app).get("/ops/health-check").body
  end

  def test_connects_to_sqlite_database_under_root_by_default
    with_env("DATABASE_URL" => nil, "RACK_ENV" => nil) { Usuba.application(root: ROOT) }

    assert_equal File.join(ROOT, "db", "development.sqlite3"), ActiveRecord::Base.connection_db_config.database
  end

  def test_prefers_database_url
    with_env("DATABASE_URL" => "sqlite3::memory:") { Usuba.application(root: ROOT) }

    assert_equal ":memory:", ActiveRecord::Base.connection_db_config.database
  end

  def test_exposes_database_url_for_tasks
    url = with_env("DATABASE_URL" => nil, "RACK_ENV" => "test") { Usuba::Application.new(root: ROOT).database_url }

    assert_equal "sqlite3:#{File.join(ROOT, "db", "test.sqlite3")}", url
  end

  def test_stores_event_data_as_binary_in_sqlite
    data_type = with_env("DATABASE_URL" => nil) { Usuba::Application.new(root: ROOT).event_data_type }

    assert_equal "binary", data_type
  end

  def test_stores_event_data_as_jsonb_in_postgres
    data_type = with_env("DATABASE_URL" => "postgres://localhost/usuba") do
      Usuba::Application.new(root: ROOT).event_data_type
    end

    assert_equal "jsonb", data_type
  end

  def test_collects_migrations_from_db_and_slices
    paths = Usuba::Application.new(root: ROOT).migrations_paths

    assert_equal [
      File.join(ROOT, "db", "migrate"),
      File.join(ROOT, "contexts", "ops", "features", "health_check", "migrate")
    ], paths
  end

  def test_loads_dependencies_from_config
    assert_equal "configured", Usuba::Application.new(root: ROOT).dependencies[:greeting]
  end

  private

  def in_memory_event_store
    RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
  end

  def with_env(vars)
    previous = vars.keys.to_h { |key| [key, ENV.fetch(key, nil)] }
    vars.each { |key, value| ENV[key] = value }
    yield
  ensure
    previous.each { |key, value| ENV[key] = value }
  end
end
