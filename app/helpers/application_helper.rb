module ApplicationHelper
  REVIEW_LABELS = { "in_review" => "確認中", "approved" => "公開中", "rejected" => "非公開" }.freeze
  STATUS_LABELS = { "offered" => "提案あり", "applied" => "応募中", "accepted" => "参加予定", "attended" => "参加済み" }.freeze

  def category_options = Category::LABELS.invert.to_a
  def category_label(key) = Category::LABELS[key]
  def cost_label(cost) = cost.zero? ? "無料" : "#{number_with_delimiter(cost)}円"
  def review_label(post) = REVIEW_LABELS[post.review_status]
  def status_label(record) = STATUS_LABELS[record.status]
end
