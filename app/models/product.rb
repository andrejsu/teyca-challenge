# frozen_string_literal: true

class Product < Sequel::Model
  MODIFIERS = [
    MODIFIER_DISCOUNT = "discount",
    MODIFIER_INCREASED_CASHBACK = "increased_cashback",
    MODIFIER_NOLOYALTY = "noloyalty"
  ].freeze
end
