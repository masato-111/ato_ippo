# 「リクエスト」のモデル。Request という名前は Rails の request と紛らわしいので避ける
class HelpRequest < ApplicationRecord
  include Reviewable

  belongs_to :user
  has_many :proposals, dependent: :destroy
  has_many :entries, dependent: :nullify

  before_validation { self.barriers = Barrier.clean(barriers) }

  validates :title, presence: true, length: { maximum: 100 }
  validates :category, inclusion: { in: Category::LABELS.keys }
  validates :barriers, presence: true

  def matching_opportunities
    Opportunity.search(category: category, barriers: barriers)
  end

  def realized?
    proposals.any?(&:attended?) || entries.any?(&:attended?)
  end

  # 機会実現率（%）。公開したリクエストのうち、実際に参加できた割合
  def self.realization_rate
    requests = approved.includes(:proposals, :entries).to_a
    return 0 if requests.empty?

    (requests.count(&:realized?) * 100.0 / requests.size).round(1)
  end
end
