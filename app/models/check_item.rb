# frozen_string_literal: true

CheckItem = Struct.new(:item, :product, :template) do
  def product_id = item[:id]

  def price = item[:price]

  def quantity = item[:quantity]

  def type = product&.type

  def value
    product&.value&.to_i
  end

  def total_cost = price * quantity

  def noloyalty? = type == Product::MODIFIER_NOLOYALTY

  def discount_value = (total_cost * discount_percent / 100.0).round(2)

  def discount_percent
    return 0.0 if noloyalty?

    template.discount + ((type == Product::MODIFIER_DISCOUNT) ? value : 0)
  end

  def cashback_value = (allowed_write_off * cashback_percent / 100.0).round(2)

  def cashback_percent
    return 0.0 if noloyalty?

    template.cashback + ((type == Product::MODIFIER_INCREASED_CASHBACK) ? value : 0)
  end

  def allowed_write_off = total_cost - discount_value

  def description
    case type
    when Product::MODIFIER_DISCOUNT then "Дополнительная скидка #{discount_percent}%"
    when Product::MODIFIER_INCREASED_CASHBACK then "Повышенный кэшбэк #{cashback_percent}%"
    when Product::MODIFIER_NOLOYALTY then "Товар не участвует в программе лояльности"
    else "На товар действуют стандартные правила программы лояльности"
    end
  end
end
