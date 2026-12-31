class ApplicationController < ActionController::Base
  include Authentication

  # 未ログインでも見られるページで Current.user を使えるようにする
  before_action :resume_session

  private
    # ログイン後に開く画面。管理者は管理画面、ほかの人は元の画面かホーム
    def after_authentication_url
      Current.user&.admin? ? admin_root_url : super
    end

    def require_student
      redirect_to root_path, alert: "ゲスト（参加する人）として登録すると使えます。" unless Current.user.student?
    end

    def require_verified_provider
      return if Current.user.verified_provider?

      redirect_to root_path, alert: "運営の確認が済んだホスト（届ける人）だけが投稿できます。"
    end
end
