# 「応募」のモデル。Application という名前は Rails 本体と紛らわしいので避ける
class Entry < ApplicationRecord
  belongs_to :user
  belongs_to :opportunity
  belongs_to :help_request, optional: true

  enum :status, { applied: 0, accepted: 1, attended: 2 }

  validates :opportunity_id, uniqueness: { scope: :user_id }
end
