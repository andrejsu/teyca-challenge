# frozen_string_literal: true

RSpec.describe ConfirmOperation do
  let(:template) { create :template }
  let(:user) { create :user, bonus: 10_000, template: }
  let(:operation) do
    create(:operation, cashback: 32, cashback_percent: 0.04,
      discount: 6, discount_percent: 0.01, check_summ: 734,
      allowed_write_off: 434, write_off: nil, done: false, user:)
  end

  def submit(write_off, operation_id: operation.id, user_id: user.id)
    described_class.call(user: {id: user_id}, operation_id:, write_off:)
  end

  context "успешное подтверждение со списанием" do
    it "пересчитывает кэшбэк и его процент от суммы к оплате, фиксирует операцию" do
      result = submit(150)
      expect(result.cashback).to eq(20.94) # (32 * (434-150)/434).round(2)
      expect(result.cashback_percent).to eq(3.62) # (20.94 / (734-6-150) * 100).round(2)
      expect(result.write_off).to eq(150)
      expect(result.done).to be(true)
    end

    it "обновляет баланс пользователя (−списание +кэшбэк)" do
      submit(150)
      expect(user.reload.bonus).to eq(10000 - 150 + 20.94)
    end

    it "возвращает ту же операцию" do
      expect(submit(150).id).to eq(operation.id)
    end

    it "обновляет исходную сумму чека на итоговую (check_summ)" do
      expect(submit(150).check_summ).to eq(578)
    end

    it "разрешает списать ровно доступную по операции сумму" do
      result = submit(434)
      expect(result.write_off).to eq(434)
      expect(result.cashback).to eq(0) # (434-434)/434 → кэшбэк обнуляется
      expect(result.done).to be(true)
    end
  end

  context "нулевое списание" do
    it "не меняет кэшбэк" do
      expect(submit(0).cashback).to eq(32)
    end

    it "считает процент кэшбэка от полной суммы к оплате минус скидка" do
      expect(submit(0).cashback_percent).to eq(4.4) # (32 / (734-6) * 100).round(2)
    end

    it "начисляет кэшбэк на баланс пользователя" do
      submit(0)
      expect(user.reload.bonus).to eq(10000 + 32)
    end
  end

  context "проценты при нулевой базе" do
    it "не делит на ноль, если allowed_write_off = 0" do
      free = create(:operation, cashback: 0, cashback_percent: 0.0,
        discount: 0, discount_percent: 0.0, check_summ: 100,
        allowed_write_off: 0, write_off: nil, done: false, user:)
      result = submit(0, operation_id: free.id)
      expect(result.cashback).to eq(0)
      expect(result.done).to be(true)
    end

    it "возвращает 0% кэшбэка, если сумма к оплате равна нулю" do
      # check_summ == discount + write_off -> to_pay = 0
      zero = create(:operation, cashback: 10, cashback_percent: 0.0,
        discount: 0, discount_percent: 0.0, check_summ: 50,
        allowed_write_off: 50, write_off: nil, done: false, user:)
      expect(submit(50, operation_id: zero.id).cashback_percent).to eq(0.0)
    end
  end

  context "валидация списания" do
    it "отклоняет списание больше доступного по операции" do
      expect { submit(500) }.to raise_error(ValidationError, /превышает/)
    end

    it "ограничивает списание балансом пользователя" do
      big = create(:operation, cashback: 100, cashback_percent: 0.01,
        discount: 0, discount_percent: 0.0, check_summ: 20000,
        allowed_write_off: 20000, write_off: nil, done: false, user:)
      expect { submit(10001, operation_id: big.id) }
        .to raise_error(ValidationError, /превышает/)
    end

    it "отклоняет отрицательное списание" do
      expect { submit(-1) }.to raise_error(ValidationError, /отрицательным/)
    end

    it "не меняет операцию и баланс при отклонённом списании" do
      expect { submit(500) }.to raise_error(ValidationError)
      expect(operation.refresh.done).to be(false)
      expect(operation.refresh.write_off).to be_nil
      expect(user.bonus.to_f).to eq(10000)
    end
  end

  context "повторное подтверждение" do
    it "отклоняет уже подтверждённую операцию" do
      submit(0)
      expect { submit(0) }.to raise_error(ValidationError, /уже подтверждена/)
    end
  end

  context "обязательные параметры запроса" do
    it "требует operation_id" do
      expect { described_class.call(user: {id: 1}, write_off: 0) }
        .to raise_error(ValidationError, /operation_id/)
    end

    it "требует write_off" do
      expect { described_class.call(user: {id: 1}, operation_id: operation.id) }
        .to raise_error(ValidationError, /write_off/)
    end

    it "требует user.id" do
      expect { described_class.call(user: {}, operation_id: operation.id, write_off: 0) }
        .to raise_error(ValidationError, /user\.id/)
    end
  end

  context "ненайденные сущности" do
    it "бросает NotFoundError для неизвестной операции" do
      expect { submit(0, operation_id: 999_999) }.to raise_error(NotFoundError, /Операция/)
    end

    it "бросает NotFoundError для неизвестного пользователя" do
      expect { submit(0, user_id: 999) }.to raise_error(NotFoundError, /Пользователь/)
    end
  end
end
