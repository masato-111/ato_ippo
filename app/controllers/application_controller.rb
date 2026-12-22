class ApplicationController < ActionController::Base
  include Authentication

  # 未ログインでも見られるページで Current.user を使えるようにする
  before_action :resume_session

  private
    def require_student
      redirect_to root_path, alert: "学生として登録した人が使える機能です。" unless Current.user.student?
    end

    def require_verified_provider
      return if Current.user.verified_provider?

      redirect_to root_path, alert: "運営の確認が済んだ提供者だけが投稿できます。"
    end
end
