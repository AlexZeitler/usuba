# frozen_string_literal: true

require "usuba"

load "ruby_event_store/active_record/tasks/migration_tasks.rake"

task :environment do
  application = Usuba::Application.new(root: Rake.application.original_dir)
  database_tasks = ActiveRecord::Tasks::DatabaseTasks

  ActiveRecord::Base.configurations = { application.env => { "url" => application.database_url } }
  database_tasks.env = application.env
  database_tasks.root = application.root
  database_tasks.db_dir = File.join(application.root, "db")
  database_tasks.migrations_paths = [File.join(application.root, "db", "migrate")]
  ActiveRecord::Base.establish_connection(application.env.to_sym)
  ENV["DATA_TYPE"] ||= application.event_data_type
end

load "active_record/railties/databases.rake"
