# 練習用データ。bin/rails db:seed は何度実行しても重複しない
return unless Rails.env.development?

def seed_user(email, attrs)
  User.find_or_create_by!(email_address: email) { |u| u.assign_attributes(attrs.merge(password: "password")) }
end

seed_user("admin@example.com", nickname: "運営", role: :admin)
seed_user("student@example.com", nickname: "そら", role: :student)
provider = seed_user("provider@example.com", nickname: "星野", role: :provider,
                     organization_name: "サンプル宇宙サークル", verified_at: Time.current)

[
  { title: "宇宙開発の仕事を知るオンライン交流会", category: "science", cost: 0, online: true, beginner_ok: true, duration_minutes: 45 },
  { title: "はじめてのWebサイト制作", category: "programming", cost: 0, online: true, beginner_ok: true, duration_minutes: 60 },
  { title: "留学生と話すオンライン英会話カフェ", category: "language", cost: 0, online: true, beginner_ok: true, duration_minutes: 45 },
  { title: "研究室見学（東京）", category: "science", cost: 1000, online: false, location: "東京都", beginner_ok: false, duration_minutes: 90 }
].each do |attrs|
  provider.opportunities.find_or_create_by!(title: attrs[:title]) do |o|
    o.assign_attributes(attrs.merge(description: "練習用のサンプルです。", requirements: "高校生・大学生",
                                    join_info: "当日の参加URLをここに表示します。", review_status: :approved))
  end
end
