# frozen_string_literal: true

class OperationsRoutes < BaseRoutes
  post "/operation" do
    result = CalculateOperation.call(parsed_body)
    OperationSerializer.call(result)
  end

  post "/submit" do
    operation = ConfirmOperation.call(parsed_body)
    SubmissionSerializer.call(operation, message: "Операция подтверждена")
  end
end
