class Admin::ReportsController < Admin::BaseController
  def resolve
    Report.unresolved.find(params[:id]).update!(resolved_at: Time.current)
    redirect_to admin_root_path, notice: "対応済みにしました。", status: :see_other
  end
end
