# frozen_string_literal: true

require "alba"

class OperationSerializer
  include Alba::Resource

  def self.call(result)
    new(result[:operation], params: {positions: result[:check_items]}).serialize
  end

  attribute(:status) { "ok" }

  one :user, resource: UserSerializer

  attribute(:operation_id) { |operation| operation.id }

  attribute(:total_cost) { |operation| Coerce.num(operation.check_summ) }

  attribute :bonus_info do |operation|
    balance = Coerce.num(operation.user.bonus)
    {
      balance:,
      allowed_write_off: Coerce.num(operation.allowed_write_off),
      cashback: Coerce.num(operation.cashback),
      cashback_percent: Coerce.num(operation.cashback_percent)
    }
  end

  attribute :discount_info do |operation|
    {
      discount: Coerce.num(operation.discount),
      discount_percent: Coerce.num(operation.discount_percent)
    }
  end

  attribute(:positions) { CheckItemSerializer.new(params[:positions]).serializable_hash }
end
