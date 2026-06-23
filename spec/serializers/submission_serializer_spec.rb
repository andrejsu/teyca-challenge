# frozen_string_literal: true

RSpec.describe SubmissionSerializer do
  let(:user) { create :user }
  let(:operation) do
    create(:operation, cashback: 21, cashback_percent: 0.04,
      discount: 6, discount_percent: 0.01, check_summ: 734,
      allowed_write_off: 434, write_off: 150, done: true, user:)
  end

  subject(:body) do
    JSON.parse(described_class.call(operation, message: "Операция подтверждена"), symbolize_names: true)
  end

  it "формирует ответ с системным сообщением" do
    expect(body[:status]).to eq("ok")
    expect(body[:message]).to eq("Операция подтверждена")
  end

  it "берёт итоги из операции и считает сумму к оплате" do
    expect(body[:operation]).to eq(
      user_id: user.id,
      cashback: 21,
      cashback_percent: 0.04,
      discount: 6,
      discount_percent: 0.01,
      write_off: 150,
      total_cost: 734
    )
  end
end
