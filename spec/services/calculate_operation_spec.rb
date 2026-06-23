# frozen_string_literal: true

RSpec.describe CalculateOperation do
  let(:product_without_modifier) { create :product }
  let(:product_noloyalty) { create :product, :with_noloyalty }
  let(:product_discount) { create :product, :with_discount, value: 10 }
  let(:product_cashback) { create :product, :with_increased_cashback, value: 15 }
  let(:undefined_product_id) { 999 }

  let(:positions) do
    [
      {id: product_without_modifier.id, price: 100, quantity: 3},
      {id: product_noloyalty.id, price: 50, quantity: 2},
      {id: product_discount.id, price: 40, quantity: 4},
      {id: product_cashback.id, price: 150, quantity: 5},
      {id: undefined_product_id, price: 200, quantity: 6}
    ]
  end

  subject(:result) { described_class.call(user_id: user.id, positions:) }

  context "пользователь c уровнем лояльности Bronze" do
    let(:template) { create :bronze_template }
    let(:user) { create :user, template: }

    it "рассчитывает агрегаты и сохраняет операцию в статусе 'не подтверждена'" do
      operation = result[:operation]
      expect(operation).to be_a(Operation)
      expect(operation.id).not_to be_nil
      expect(operation.check_summ).to eq(2510)
      expect(operation.discount).to eq(16)
      expect(operation.discount_percent).to eq(0.64)
      expect(operation.cashback).to eq(232.2)
      expect(operation.cashback_percent).to eq(9.7)
      expect(operation.allowed_write_off).to eq(2394) # noloyalty-позиция исключена
      expect(operation.done).to be(false)
      expect(operation.write_off).to be_nil
      expect(Operation[operation.id]).not_to be_nil
    end

    it "возвращает позиции как объекты CheckItem" do
      check_items = result[:check_items]
      check_items_by_ids = result[:check_items].group_by(&:product_id)

      expect(check_items).to all(be_a(CheckItem))
      expect(check_items.size).to eq(5)

      check_item = check_items_by_ids[product_without_modifier.id].first
      expect(check_item.product_id).to eq(product_without_modifier.id)
      expect(check_item.price).to eq(100)
      expect(check_item.quantity).to eq(3)
      expect(check_item.type).to be_nil
      expect(check_item.value).to be_nil
      expect(check_item.total_cost).to eq(300)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(0)
      expect(check_item.discount_percent).to eq(0)
      expect(check_item.cashback_value).to eq(15)
      expect(check_item.cashback_percent).to eq(5.0)
      expect(check_item.allowed_write_off).to eq(300)
      expect(check_item.description).to eq("На товар действуют стандартные правила программы лояльности")

      check_item = check_items_by_ids[product_noloyalty.id].first
      expect(check_item.product_id).to eq(product_noloyalty.id)
      expect(check_item.price).to eq(50)
      expect(check_item.quantity).to eq(2)
      expect(check_item.type).to eq("noloyalty")
      expect(check_item.value).to eq(0)
      expect(check_item.total_cost).to eq(100)
      expect(check_item.noloyalty?).to be_truthy
      expect(check_item.discount_value).to eq(0)
      expect(check_item.discount_percent).to eq(0)
      expect(check_item.cashback_value).to eq(0)
      expect(check_item.cashback_percent).to eq(0)
      expect(check_item.allowed_write_off).to eq(100)
      expect(check_item.description).to eq("Товар не участвует в программе лояльности")

      check_item = check_items_by_ids[product_discount.id].first
      expect(check_item.product_id).to eq(product_discount.id)
      expect(check_item.price).to eq(40)
      expect(check_item.quantity).to eq(4)
      expect(check_item.type).to eq("discount")
      expect(check_item.value).to eq(10)
      expect(check_item.total_cost).to eq(160)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(16)
      expect(check_item.discount_percent).to eq(10)
      expect(check_item.cashback_value).to eq(7.2)
      expect(check_item.cashback_percent).to eq(5)
      expect(check_item.allowed_write_off).to eq(144)
      expect(check_item.description).to eq("Дополнительная скидка 10%")

      check_item = check_items_by_ids[product_cashback.id].first
      expect(check_item.product_id).to eq(product_cashback.id)
      expect(check_item.price).to eq(150)
      expect(check_item.quantity).to eq(5)
      expect(check_item.type).to eq("increased_cashback")
      expect(check_item.value).to eq(15)
      expect(check_item.total_cost).to eq(750)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(0)
      expect(check_item.discount_percent).to eq(0)
      expect(check_item.cashback_value).to eq(150)
      expect(check_item.cashback_percent).to eq(20.0)
      expect(check_item.allowed_write_off).to eq(750)
      expect(check_item.description).to eq("Повышенный кэшбэк 20%")

      check_item = check_items_by_ids[undefined_product_id].first
      expect(check_item.product_id).to eq(undefined_product_id)
      expect(check_item.price).to eq(200)
      expect(check_item.quantity).to eq(6)
      expect(check_item.type).to be_nil
      expect(check_item.value).to be_nil
      expect(check_item.total_cost).to eq(1200)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(0)
      expect(check_item.discount_percent).to eq(0)
      expect(check_item.cashback_value).to eq(60)
      expect(check_item.cashback_percent).to eq(5.0)
      expect(check_item.allowed_write_off).to eq(1200)
      expect(check_item.description).to eq("На товар действуют стандартные правила программы лояльности")
    end
  end

  context "пользователь c уровнем лояльности Silver" do
    let(:template) { create :silver_template }
    let(:user) { create :user, template: }

    it "рассчитывает агрегаты и сохраняет операцию в статусе 'не подтверждена'" do
      operation = result[:operation]
      expect(operation).to be_a(Operation)
      expect(operation.id).not_to be_nil
      expect(operation.check_summ).to eq(2510)
      expect(operation.discount).to eq(136.5)
      expect(operation.discount_percent).to eq(5.44)
      expect(operation.cashback).to eq(220.55)
      expect(operation.cashback_percent).to eq(9.7)
      expect(operation.allowed_write_off).to eq(2273.5) # noloyalty-позиция исключена
      expect(operation.done).to be(false)
      expect(operation.write_off).to be_nil
      expect(Operation[operation.id]).not_to be_nil
    end

    it "возвращает позиции как объекты CheckItem" do
      check_items = result[:check_items]
      check_items_by_ids = result[:check_items].group_by(&:product_id)

      expect(check_items).to all(be_a(CheckItem))
      expect(check_items.size).to eq(5)

      check_item = check_items_by_ids[product_without_modifier.id].first
      expect(check_item.product_id).to eq(product_without_modifier.id)
      expect(check_item.price).to eq(100)
      expect(check_item.quantity).to eq(3)
      expect(check_item.type).to be_nil
      expect(check_item.value).to be_nil
      expect(check_item.total_cost).to eq(300)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(15)
      expect(check_item.discount_percent).to eq(5)
      expect(check_item.cashback_value).to eq(14.25)
      expect(check_item.cashback_percent).to eq(5.0)
      expect(check_item.allowed_write_off).to eq(285.0)
      expect(check_item.description).to eq("На товар действуют стандартные правила программы лояльности")

      check_item = check_items_by_ids[product_noloyalty.id].first
      expect(check_item.product_id).to eq(product_noloyalty.id)
      expect(check_item.price).to eq(50)
      expect(check_item.quantity).to eq(2)
      expect(check_item.type).to eq("noloyalty")
      expect(check_item.value).to eq(0)
      expect(check_item.total_cost).to eq(100)
      expect(check_item.noloyalty?).to be_truthy
      expect(check_item.discount_value).to eq(0)
      expect(check_item.discount_percent).to eq(0)
      expect(check_item.cashback_value).to eq(0)
      expect(check_item.cashback_percent).to eq(0)
      expect(check_item.allowed_write_off).to eq(100)
      expect(check_item.description).to eq("Товар не участвует в программе лояльности")

      check_item = check_items_by_ids[product_discount.id].first
      expect(check_item.product_id).to eq(product_discount.id)
      expect(check_item.price).to eq(40)
      expect(check_item.quantity).to eq(4)
      expect(check_item.type).to eq("discount")
      expect(check_item.value).to eq(10)
      expect(check_item.total_cost).to eq(160)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(24.0)
      expect(check_item.discount_percent).to eq(15)
      expect(check_item.cashback_value).to eq(6.8)
      expect(check_item.cashback_percent).to eq(5)
      expect(check_item.allowed_write_off).to eq(136.0)
      expect(check_item.description).to eq("Дополнительная скидка 15%")

      check_item = check_items_by_ids[product_cashback.id].first
      expect(check_item.product_id).to eq(product_cashback.id)
      expect(check_item.price).to eq(150)
      expect(check_item.quantity).to eq(5)
      expect(check_item.type).to eq("increased_cashback")
      expect(check_item.value).to eq(15)
      expect(check_item.total_cost).to eq(750)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(37.5)
      expect(check_item.discount_percent).to eq(5)
      expect(check_item.cashback_value).to eq(142.5)
      expect(check_item.cashback_percent).to eq(20.0)
      expect(check_item.allowed_write_off).to eq(712.5)
      expect(check_item.description).to eq("Повышенный кэшбэк 20%")

      check_item = check_items_by_ids[undefined_product_id].first
      expect(check_item.product_id).to eq(undefined_product_id)
      expect(check_item.price).to eq(200)
      expect(check_item.quantity).to eq(6)
      expect(check_item.type).to be_nil
      expect(check_item.value).to be_nil
      expect(check_item.total_cost).to eq(1200)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(60)
      expect(check_item.discount_percent).to eq(5)
      expect(check_item.cashback_value).to eq(57)
      expect(check_item.cashback_percent).to eq(5.0)
      expect(check_item.allowed_write_off).to eq(1140)
      expect(check_item.description).to eq("На товар действуют стандартные правила программы лояльности")
    end
  end

  context "пользователь c уровнем лояльности Gold" do
    let(:template) { create :gold_template }
    let(:user) { create :user, template: }

    it "рассчитывает агрегаты и сохраняет операцию в статусе 'не подтверждена'" do
      operation = result[:operation]
      expect(operation).to be_a(Operation)
      expect(operation.id).not_to be_nil
      expect(operation.check_summ).to eq(2510)
      expect(operation.discount).to eq(377.5)
      expect(operation.discount_percent).to eq(15.04)
      expect(operation.cashback).to eq(95.63)
      expect(operation.cashback_percent).to eq(4.71)
      expect(operation.allowed_write_off).to eq(2032.5) # noloyalty-позиция исключена
      expect(operation.done).to be(false)
      expect(operation.write_off).to be_nil
      expect(Operation[operation.id]).not_to be_nil
    end

    it "возвращает позиции как объекты CheckItem" do
      check_items = result[:check_items]
      check_items_by_ids = result[:check_items].group_by(&:product_id)

      expect(check_items).to all(be_a(CheckItem))
      expect(check_items.size).to eq(5)

      check_item = check_items_by_ids[product_without_modifier.id].first
      expect(check_item.product_id).to eq(product_without_modifier.id)
      expect(check_item.price).to eq(100)
      expect(check_item.quantity).to eq(3)
      expect(check_item.type).to be_nil
      expect(check_item.value).to be_nil
      expect(check_item.total_cost).to eq(300)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(45.0)
      expect(check_item.discount_percent).to eq(15)
      expect(check_item.cashback_value).to eq(0)
      expect(check_item.cashback_percent).to eq(0)
      expect(check_item.allowed_write_off).to eq(255)
      expect(check_item.description).to eq("На товар действуют стандартные правила программы лояльности")

      check_item = check_items_by_ids[product_noloyalty.id].first
      expect(check_item.product_id).to eq(product_noloyalty.id)
      expect(check_item.price).to eq(50)
      expect(check_item.quantity).to eq(2)
      expect(check_item.type).to eq("noloyalty")
      expect(check_item.value).to eq(0)
      expect(check_item.total_cost).to eq(100)
      expect(check_item.noloyalty?).to be_truthy
      expect(check_item.discount_value).to eq(0)
      expect(check_item.discount_percent).to eq(0)
      expect(check_item.cashback_value).to eq(0)
      expect(check_item.cashback_percent).to eq(0)
      expect(check_item.allowed_write_off).to eq(100)
      expect(check_item.description).to eq("Товар не участвует в программе лояльности")

      check_item = check_items_by_ids[product_discount.id].first
      expect(check_item.product_id).to eq(product_discount.id)
      expect(check_item.price).to eq(40)
      expect(check_item.quantity).to eq(4)
      expect(check_item.type).to eq("discount")
      expect(check_item.value).to eq(10)
      expect(check_item.total_cost).to eq(160)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(40)
      expect(check_item.discount_percent).to eq(25)
      expect(check_item.cashback_value).to eq(0)
      expect(check_item.cashback_percent).to eq(0)
      expect(check_item.allowed_write_off).to eq(120)
      expect(check_item.description).to eq("Дополнительная скидка 25%")

      check_item = check_items_by_ids[product_cashback.id].first
      expect(check_item.product_id).to eq(product_cashback.id)
      expect(check_item.price).to eq(150)
      expect(check_item.quantity).to eq(5)
      expect(check_item.type).to eq("increased_cashback")
      expect(check_item.value).to eq(15)
      expect(check_item.total_cost).to eq(750)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(112.5)
      expect(check_item.discount_percent).to eq(15)
      expect(check_item.cashback_value).to eq(95.63)
      expect(check_item.cashback_percent).to eq(15.0)
      expect(check_item.allowed_write_off).to eq(637.5)
      expect(check_item.description).to eq("Повышенный кэшбэк 15%")

      check_item = check_items_by_ids[undefined_product_id].first
      expect(check_item.product_id).to eq(undefined_product_id)
      expect(check_item.price).to eq(200)
      expect(check_item.quantity).to eq(6)
      expect(check_item.type).to be_nil
      expect(check_item.value).to be_nil
      expect(check_item.total_cost).to eq(1200)
      expect(check_item.noloyalty?).to be_falsey
      expect(check_item.discount_value).to eq(180)
      expect(check_item.discount_percent).to eq(15)
      expect(check_item.cashback_value).to eq(0)
      expect(check_item.cashback_percent).to eq(0)
      expect(check_item.allowed_write_off).to eq(1020)
      expect(check_item.description).to eq("На товар действуют стандартные правила программы лояльности")
    end
  end

  context "невалидные параметры" do
    it "бросает NotFoundError для неизвестного пользователя" do
      expect { described_class.call(user_id: 999, positions: positions) }
        .to raise_error(NotFoundError, /Пользователь/)
    end

    it "бросает ValidationError при некорректных данных" do
      expect { described_class.call(user_id: 1, positions: []) }
        .to raise_error(ValidationError)
    end
  end
end
