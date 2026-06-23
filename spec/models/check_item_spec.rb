# frozen_string_literal: true

RSpec.describe CheckItem do
  let(:bronze) { create :bronze_template } # discount 0, cashback 5
  let(:silver) { create :silver_template } # discount 5, cashback 5
  let(:gold) { create :gold_template } # discount 15, cashback 0

  def position(price:, quantity:, product: nil, template: bronze, id: 1)
    described_class.new({id: id, price: price, quantity: quantity}, product, template)
  end

  context "товар без модификатора (нет в products)" do
    subject { position(price: 100, quantity: 3) }

    it "берёт проценты только из уровня лояльности (в процентных пунктах)" do
      expect(subject.discount_percent).to eq(0)
      expect(subject.cashback_percent).to eq(5)
    end

    it "считает суммы позиции" do
      expect(subject.total_cost).to eq(300)
      expect(subject.discount_value).to eq(0)
      expect(subject.allowed_write_off).to eq(300)
      expect(subject.cashback_value).to eq(15)
    end

    it "не имеет типа и значения, описывается стандартными правилами" do
      expect(subject.type).to be_nil
      expect(subject.value).to be_nil
      expect(subject.description).to eq("На товар действуют стандартные правила программы лояльности")
      expect(subject).not_to be_noloyalty
    end

    it "пробрасывает идентификатор, цену и количество позиции" do
      item = position(price: 50, quantity: 2, id: 7)
      expect(item.product_id).to eq(7)
      expect(item.price).to eq(50)
      expect(item.quantity).to eq(2)
    end
  end

  context "модификатор discount" do
    let(:product) { create :product, :with_discount, value: 15 }

    subject { position(price: 40, quantity: 1, product:) }

    it "суммирует скидку уровня и товара (в процентных пунктах)" do
      expect(subject.discount_percent).to eq(15) # 0 (bronze) + 15 (товар)
      expect(subject.discount_value).to eq(6) # 40 * 15 / 100
      expect(subject.allowed_write_off).to eq(34) # 40 − 6
    end

    it "начисляет кэшбэк на сумму после скидки" do
      expect(subject.cashback_percent).to eq(5)
      expect(subject.cashback_value).to eq(1.7) # (34 * 5 / 100).round(2)
    end

    it "описывает модификатор итоговым процентом скидки" do
      expect(subject.type).to eq("discount")
      expect(subject.value).to eq(15)
      expect(subject.description).to eq("Дополнительная скидка 15%")
    end
  end

  context "модификатор increased_cashback" do
    let(:product) { create :product, :with_increased_cashback, value: 10 }

    subject { position(price: 50, quantity: 2, product:) }

    it "суммирует кэшбэк уровня и товара (в процентных пунктах)" do
      expect(subject.cashback_percent).to eq(15) # 5 (bronze) + 10 (товар)
      expect(subject.cashback_value).to eq(15) # 100 * 15 / 100
      expect(subject.discount_percent).to eq(0)
    end

    it "описывает модификатор итоговым процентом кэшбэка" do
      expect(subject.type).to eq("increased_cashback")
      expect(subject.value).to eq(10)
      expect(subject.description).to eq("Повышенный кэшбэк 15%")
    end
  end

  context "модификатор noloyalty" do
    let(:product) { create :product, :with_noloyalty }

    subject { position(price: 150, quantity: 2, product:) }

    it "обнуляет скидку и кэшбэк и помечается как noloyalty" do
      expect(subject).to be_noloyalty
      expect(subject.discount_percent).to eq(0.0)
      expect(subject.discount_value).to eq(0)
      expect(subject.cashback_percent).to eq(0.0)
      expect(subject.cashback_value).to eq(0)
    end

    it "оставляет полную сумму к оплате и не имеет значения модификатора" do
      expect(subject.allowed_write_off).to eq(300) # скидки нет
      expect(subject.value).to eq(0)
      expect(subject.description).to eq("Товар не участвует в программе лояльности")
    end
  end

  context "уровень Bronze (только кэшбэк)" do
    subject { position(price: 100, quantity: 1, template: bronze) }

    it "даёт кэшбэк без скидки" do
      expect(subject.discount_percent).to eq(0)
      expect(subject.discount_value).to eq(0)
      expect(subject.cashback_percent).to eq(5)
      expect(subject.cashback_value).to eq(5) # 100 * 5 / 100
    end
  end

  context "уровень Silver (скидка и кэшбэк)" do
    let(:product) { create :product, :with_discount, value: 15 }

    subject { position(price: 100, quantity: 1, product:, template: silver) }

    it "суммирует скидку уровня и товара и начисляет кэшбэк на остаток" do
      expect(subject.discount_percent).to eq(20) # 5 (silver) + 15 (товар)
      expect(subject.discount_value).to eq(20) # 100 * 20 / 100
      expect(subject.allowed_write_off).to eq(80) # 100 − 20
      expect(subject.cashback_percent).to eq(5)
      expect(subject.cashback_value).to eq(4) # 80 * 5 / 100
      expect(subject.description).to eq("Дополнительная скидка 20%")
    end
  end

  context "уровень Gold (только скидка)" do
    subject { position(price: 100, quantity: 1, template: gold) }

    it "применяет скидку уровня без кэшбэка (в процентных пунктах)" do
      expect(subject.discount_percent).to eq(15)
      expect(subject.discount_value).to eq(15)
      expect(subject.allowed_write_off).to eq(85) # 100 − 15
      expect(subject.cashback_percent).to eq(0)
      expect(subject.cashback_value).to eq(0)
    end
  end
end
