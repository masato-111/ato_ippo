class RegistrationsController < ApplicationController
  allow_unauthenticated_access

  def new
    @user = User.new(role: params[:role] == "provider" ? :provider : :student)
  end

  def create
    @user = User.new(user_params)
    # 管理者は画面から作れない。student / provider 以外は student にする
    @user.role = params.dig(:user, :role) == "provider" ? :provider : :student

    if @user.save
      start_new_session_for @user
      redirect_to mypage_path, notice: "登録しました。"
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def user_params
      params.expect(user: [ :nickname, :email_address, :password, :password_confirmation, :organization_name ])
    end
end
