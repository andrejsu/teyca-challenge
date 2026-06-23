require "sequel"
require "logger"

DB = Sequel.connect(
  adapter: ENV.fetch("DB_ADAPTER", "sqlite"),
  database: ENV.fetch("DB_NAME", File.expand_path("../test.db", __dir__)),
  max_connections: ENV.fetch("DB_POOL", 5).to_i,
  pool_timeout: 5,
  logger: ((ENV["RACK_ENV"] == "development") ? Logger.new($stdout) : nil)
)

Sequel::Model.db = DB
