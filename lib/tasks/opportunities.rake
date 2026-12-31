namespace :opportunities do
  desc "公開情報から集めた機会（db/public_opportunities.yml）を登録・更新する"
  task import: :environment do
    checked_on = Date.new(2026, 12, 26)
    items = YAML.safe_load_file(Rails.root.join("db/public_opportunities.yml"))

    editor = User.find_or_create_by!(email_address: "editor@yoidon.invalid") do |user|
      user.assign_attributes(nickname: "編集部", role: :provider, organization_name: "よーいドン編集部",
                             password: SecureRandom.base58(32)) # だれもログインしないアカウント
    end

    Opportunity.transaction do
      items.each do |item|
        opportunity = editor.opportunities.find_or_initialize_by(external_url: item["url"], title: item["title"])
        opportunity.update!(
          category: item["category"], organizer: item["organizer"], description: item["description"],
          requirements: item["requirements"], cost: 0, online: item.fetch("online", false), location: item["location"],
          transport_support: item.fetch("transport_support", false), beginner_ok: item.fetch("beginner_ok", false),
          duration_minutes: item["duration"], checked_on: checked_on, review_status: :approved,
          starts_at: item["starts_at"] && Time.zone.parse(item["starts_at"].to_s),
          apply_by: item["apply_by"] && Time.zone.parse(item["apply_by"].to_s)
        )
      end

      # 練習用のサンプルは、本物と混ざらないように非公開にする
      Opportunity.where(external_url: nil, description: "練習用のサンプルです。").find_each(&:rejected!)
    end

    puts "#{items.size}件を登録しました。いま公開中の機会：#{Opportunity.open_now.count}件"
  end
end
