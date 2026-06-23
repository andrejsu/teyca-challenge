# frozen_string_literal: true

require "bigdecimal"

RSpec.describe Coerce do
  describe ".num" do
    it "возвращает nil для nil" do
      expect(described_class.num(nil)).to be_nil
    end

    it "возвращает Integer для целого значения" do
      result = described_class.num(BigDecimal(10000))
      expect(result).to eq(10000)
      expect(result).to be_a(Integer)
    end

    it "сохраняет дробное значение как Float" do
      expect(described_class.num(BigDecimal("10.5"))).to eq(10.5)
    end
  end
end
