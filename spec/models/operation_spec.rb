# frozen_string_literal: true

RSpec.describe Operation do
  let!(:user) { create :user }
  let(:valid_attrs) do
    {
      user_id: user.id, cashback: 32, cashback_percent: 0.04,
      discount: 6, discount_percent: 0.01, check_summ: 734,
      allowed_write_off: 434, write_off: nil, done: false
    }
  end

  it "валиден с корректными атрибутами" do
    expect(described_class.new(valid_attrs)).to be_valid
  end

  it "требует user_id" do
    operation = described_class.new(valid_attrs.merge(user_id: nil))
    expect(operation).not_to be_valid
    expect(operation.errors[:user_id]).not_to be_empty
  end

  it "не допускает отрицательные суммы" do
    operation = described_class.new(valid_attrs.merge(check_summ: -5))
    expect(operation).not_to be_valid
    expect(operation.errors[:check_summ]).not_to be_empty
  end

  it "разрешает пустой write_off (до подтверждения)" do
    expect(described_class.new(valid_attrs.merge(write_off: nil))).to be_valid
  end

  it "не допускает отрицательный write_off" do
    expect(described_class.new(valid_attrs.merge(write_off: -1))).not_to be_valid
  end

  it "запрещает write_off больше allowed_write_off" do
    operation = described_class.new(valid_attrs.merge(allowed_write_off: 100, write_off: 150))
    expect(operation).not_to be_valid
    expect(operation.errors[:write_off]).to include(a_string_matching(/allowed_write_off/))
  end

  it "допускает оба булевых значения done" do
    expect(described_class.new(valid_attrs.merge(done: false))).to be_valid
    expect(described_class.new(valid_attrs.merge(done: true))).to be_valid
  end

  it "связан с пользователем" do
    operation = described_class.create(valid_attrs)
    expect(operation.user).to eq(user)
  end
end
