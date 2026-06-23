require "sinatra/base"
require "json"
require "sequel"
require "alba"

APP_ROOT = File.expand_path("..", __dir__)
ENV["RACK_ENV"] ||= "development"

unless ENV["RACK_ENV"] == "production"
  require "dotenv"
  Dotenv.load(
    File.join(APP_ROOT, ".env.#{ENV["RACK_ENV"]}"),
    File.join(APP_ROOT, ".env")
  )
end

require_relative "database"

%w[
  lib/errors.rb
  lib/coerce.rb
  app/models
  app/middleware
  app/serializers/user_serializer.rb
  app/serializers
  app/validators
  app/services
  app/routes/base_routes.rb
  app/routes
].each do |path|
  full = File.join(APP_ROOT, path)
  if File.directory?(full)
    Dir[File.join(full, "*.rb")].sort.each { |file| require file }
  else
    require full
  end
end
