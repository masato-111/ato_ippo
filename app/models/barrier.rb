# 「壁」と、それを越えるために機会側に必要な条件の対応表
module Barrier
  LABELS = {
    "money"      => "お金がかかる",
    "distance"   => "近くに機会がない",
    "mentor"     => "教えてくれる人がいない",
    "experience" => "経験や知識が足りない",
    "start"      => "何から始めればいいか分からない",
    "condition"  => "参加条件を満たせない",
    "other"      => "その他"
  }.freeze

  # 壁の名前だけを残す（空文字や知らない値を捨てる）
  def self.clean(values)
    Array(values).map(&:to_s) & LABELS.keys
  end
end
