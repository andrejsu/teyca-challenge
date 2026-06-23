# frozen_string_literal: true

if Encoding.default_external != Encoding::UTF_8 && !ENV["UTF8"]
  require "rbconfig"
  exec({"UTF8" => "1", "LANG" => "en_US.UTF-8", "LC_ALL" => "en_US.UTF-8"},
    RbConfig.ruby, $PROGRAM_NAME, *ARGV)
end

ENV["RACK_ENV"] = "test"

require_relative "../config/application"
require "rspec"

Dir[File.join(__dir__, "support", "**", "*.rb")].sort.each { |file| require file }

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed

  config.around(:each) do |example|
    DB.transaction(rollback: :always) { example.run }
  end
end
