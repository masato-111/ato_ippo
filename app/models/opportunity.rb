class Opportunity < ApplicationRecord
  include Reviewable

  belongs_to :provider, class_name: "User"
  has_many :entries, dependent: :destroy

  validates :title, :description, :requirements, presence: true
  validates :category, inclusion: { in: Category::LABELS.keys }
  validates :cost, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # 外部の機会だけ、所要時間なし（自分のペース）を許す
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :duration_minutes, presence: true, unless: :external?
  validates :external_url, format: { with: %r{\Ahttps://[^\s]+\z} }, allow_nil: true
  validates :organizer, :checked_on, presence: true, if: :external?
  validates :location, presence: true, unless: :online?

  # 開催日も申込締切も過ぎていないもの
  scope :open_now, -> {
    approved.where("starts_at IS NULL OR starts_at > ?", Time.current)
            .where("apply_by IS NULL OR apply_by > ?", Time.current)
  }

  # 主催者の公式サイトへ案内する機会か
  def external? = external_url.present?

  def organizer_name = external? ? organizer : provider.organization_name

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
    if max_minutes.present?
      # 自分のペースで進められるもの（所要時間なし）も含める
      result = result.where(duration_minutes: ..max_minutes.to_i).or(result.where(duration_minutes: nil))
    end
    result.order(Arel.sql("starts_at IS NULL"), :starts_at, :id)
  end
end
