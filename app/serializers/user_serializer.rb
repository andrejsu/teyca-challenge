# frozen_string_literal: true

require "alba"

class UserSerializer
  include Alba::Resource

  attributes :id, :template_id, :name

  attribute(:bonus) { |user| Coerce.num(user.bonus) }
end
