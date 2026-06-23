# frozen_string_literal: true

module Coerce
  module_function

  def num(value)
    return nil if value.nil?

    float = value.to_f
    (float == float.to_i) ? float.to_i : float
  end
end
