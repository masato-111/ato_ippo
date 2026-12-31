namespace :admin do
  desc "環境変数 ADMIN_EMAIL と ADMIN_PASSWORD から管理者を用意する"
  task setup: :environment do
    email, password = ENV.values_at("ADMIN_EMAIL", "ADMIN_PASSWORD")
    if email.blank? || password.blank?
      puts "ADMIN_EMAIL と ADMIN_PASSWORD がないので、管理者は作りません"
      next
    end

    user = User.find_or_initialize_by(email_address: email)
    user.nickname = "運営" if user.nickname.blank?
    user.update!(role: :admin, password: password)
    puts "管理者を用意しました"
  end
end
