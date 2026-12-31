class Admin::UsersController < Admin::BaseController
  def verify
    User.provider.find(params[:id]).update!(verified_at: Time.current)
    redirect_to admin_root_path, notice: "ホストを確認済みにしました。", status: :see_other
  end
end
