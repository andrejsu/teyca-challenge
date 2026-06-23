# frozen_string_literal: true

class CalculateOperation
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @params = params
    @user_id = params[:user_id]
    @items = params[:positions] || []
  end

  def call
    OperationValidator.new(@params).validate!

    user = User[@user_id]
    raise NotFoundError, "Пользователь не найден" unless user

    check_items = @items.map { |item| CheckItem.new(item, Product[item[:id]], user.template) }

    total_original = check_items.sum(&:total_cost)
    total_discount = check_items.sum(&:discount_value)
    total_cashback = check_items.sum(&:cashback_value)
    loyalty_base = check_items.reject(&:noloyalty?).sum(&:allowed_write_off)

    operation = Operation.create(
      user_id: user.id,
      cashback: total_cashback,
      cashback_percent: percent(total_cashback, loyalty_base),
      discount: total_discount,
      discount_percent: percent(total_discount, total_original),
      check_summ: total_original,
      allowed_write_off: loyalty_base,
      write_off: nil,
      done: false
    )

    {operation:, check_items:}
  end

  private

  def percent(part, whole)
    whole.zero? ? 0.0 : (part.to_f / whole * 100).round(2)
  end
end
