# frozen_string_literal: true

require "alba"

class SubmissionSerializer
  include Alba::Resource

  def self.call(operation, message:)
    new(operation, params: {message: message}).serialize
  end

  attribute(:status) { "ok" }

  attribute(:message) { params[:message] }

  attribute :operation do |operation|
    {
      user_id: operation.user_id,
      cashback: Coerce.num(operation.cashback),
      cashback_percent: operation.cashback_percent.to_f,
      discount: Coerce.num(operation.discount),
      discount_percent: operation.discount_percent.to_f,
      write_off: Coerce.num(operation.write_off),
      total_cost: Coerce.num(operation.check_summ)
    }
  end
end
