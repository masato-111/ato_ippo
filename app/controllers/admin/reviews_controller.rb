class Admin::ReviewsController < Admin::BaseController
  def update
    model = Report::TYPES.fetch(params[:type]) { raise ActiveRecord::RecordNotFound }
    post = model.find(params[:id])
    params[:decision] == "approve" ? post.approved! : post.rejected!
    redirect_to admin_root_path, notice: "審査結果を保存しました。", status: :see_other
  end
end
