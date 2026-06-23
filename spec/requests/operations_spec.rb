# frozen_string_literal: true

RSpec.describe "Operations API" do
  let(:template) { create :bronze_template }
  let(:user) { create :user, bonus: 1000, template: }
  let(:positions) do
    [
      {id: 1, price: 100, quantity: 3},
      {id: 2, price: 50, quantity: 2},
      {id: 3, price: 40, quantity: 1},
      {id: 4, price: 150, quantity: 2}
    ]
  end

  describe "POST /operation" do
    it "возвращает расчёт и сохраняет операцию" do
      expect {
        post_json "/operation", {user_id: user.id, positions:}
      }.to change { Operation.count }.by(1)

      expect(last_response.status).to eq(200)
    end

    it "возвращает 422 при некорректных данных" do
      post_json "/operation", {user_id: user.id}
      expect(last_response.status).to eq(422)
      expect(json_body[:status]).to eq("error")
    end

    it "возвращает 404 для неизвестного пользователя" do
      post_json "/operation", {user_id: 999, positions: positions}
      expect(last_response.status).to eq(404)
    end

    it "возвращает 422 на невалидный JSON" do
      post "/operation", "{not json", "CONTENT_TYPE" => "application/json"
      expect(last_response.status).to eq(422)
      expect(json_body[:message]).to match(/JSON/)
    end
  end

  describe "POST /submit" do
    let(:operation) { create :operation, user: }

    it "подтверждает операцию, пересчитывает кэшбэк и баланс" do
      post_json "/submit", {user: {id: user.id}, operation_id: operation.id, write_off: 10}
      expect(last_response.status).to eq(200)
    end

    it "возвращает 422 при списании больше доступного" do
      post_json "/submit", {user: {id: user.id}, operation_id: operation.id, write_off: 999_999}
      expect(last_response.status).to eq(422)
    end

    it "возвращает 404 для неизвестной операции" do
      post_json "/submit", {user: {id: 1}, operation_id: 999_999, write_off: 0}
      expect(last_response.status).to eq(404)
    end
  end

  it "возвращает 404 на неизвестный путь" do
    post "/nope"
    expect(last_response.status).to eq(404)
  end
end
