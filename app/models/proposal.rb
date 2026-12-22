class Proposal < ApplicationRecord
  include Reviewable

  belongs_to :help_request
  belongs_to :provider, class_name: "User"

  enum :status, { offered: 0, accepted: 1, attended: 2 }

  # 「頑張ってください」だけの投稿を防ぐため、日時と参加方法を必須にする
  validates :title, :description, :schedule, :join_info, presence: true
  validates :cost, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0 }
end
