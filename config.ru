require_relative "config/application"

use Middleware::ErrorHandler

run OperationsRoutes
