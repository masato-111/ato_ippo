class Opportunity < ApplicationRecord
  include Reviewable

  belongs_to :provider, class_name: "User"
  has_many :entries, dependent: :destroy

  validates :title, :description, :requirements, presence: true
  validates :category, inclusion: { in: Category::LABELS.keys }
  validates :cost, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0 }
  validates :location, presence: true, unless: :online?

  scope :open_now, -> { approved.where("starts_at IS NULL OR starts_at > ?", Time.current) }

  # このサービスの中心：選ばれた壁を越えられる機会だけに絞る
  def self.overcoming(barriers)
    barriers = Barrier.clean(barriers)
    result = all
    result = result.where(cost: 0) if barriers.include?("money")
    result = result.where(online: true).or(result.where(transport_support: true)) if barriers.include?("distance")
    result = result.where(beginner_ok: true) if barriers.intersect?(%w[experience start])
    result
  end

  def self.search(category: nil, barriers: [], max_minutes: nil)
    result = open_now.overcoming(barriers)
    result = result.where(category: category) if category.present?
    result = result.where(duration_minutes: ..max_minutes.to_i) if max_minutes.present?
    result.order(Arel.sql("starts_at IS NULL"), :starts_at, :id)
  end
end
