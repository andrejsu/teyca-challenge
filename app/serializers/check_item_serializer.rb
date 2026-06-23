# frozen_string_literal: true

require "alba"

class CheckItemSerializer
  include Alba::Resource

  attribute(:id) { |item| item.product_id }

  attributes :price, :quantity, :type, :value,
    :description, :discount_percent, :discount_value
end
