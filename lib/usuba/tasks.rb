# frozen_string_literal: true

require "usuba"

load "ruby_event_store/active_record/tasks/migration_tasks.rake"

namespace :usuba do
  task :configure do
    application = Usuba::Application.new(root: Rake.application.original_dir)
    ENV["DATABASE_URL"] ||= application.database_url
    ENV["DATA_TYPE"] ||= application.event_data_type
    ENV["MIGRATION_PATH"] ||= File.join(application.root, "db", "migrate")
    FileUtils.mkdir_p(ENV.fetch("MIGRATION_PATH"))
  end

  namespace :projections do
    desc "Reset all projections and replay their events"
    task rebuild: :environment do
      Usuba::Application.new(root: Rake.application.original_dir).build.rebuild_projections
    end
  end

  namespace :processors do
    desc "Run all processors once"
    task run: :environment do
      Usuba::Application.new(root: Rake.application.original_dir).build.run_processors
    end

    desc "Run all processors continuously (INTERVAL seconds, default 5)"
    task work: :environment do
      app = Usuba::Application.new(root: Rake.application.original_dir).build
      interval = Float(ENV.fetch("INTERVAL", "5"))
      loop do
        app.run_processors
        sleep interval
      end
    end
  end
end

Rake::Task.tasks.select { |task| task.name.start_with?("db:migrations:") }.each do |task|
  task.enhance(["usuba:configure"])
end

task environment: "usuba:configure" do
  application = Usuba::Application.new(root: Rake.application.original_dir)
  database_tasks = ActiveRecord::Tasks::DatabaseTasks

  ActiveRecord::Base.configurations = { application.env => { "url" => application.database_url } }
  database_tasks.env = application.env
  database_tasks.root = application.root
  database_tasks.db_dir = File.join(application.root, "db")
  database_tasks.migrations_paths = application.migrations_paths
  ActiveRecord::Base.establish_connection(application.env.to_sym)
end

load "active_record/railties/databases.rake"
