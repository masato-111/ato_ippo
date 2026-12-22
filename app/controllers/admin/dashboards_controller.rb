class Admin::DashboardsController < Admin::BaseController
  def show
    @providers = User.provider.where(verified_at: nil)
    @posts = Report::TYPES.values.flat_map { |model| model.in_review.order(:created_at).to_a }
    @reports = Report.unresolved.includes(:reporter, :reportable)
    @rate = HelpRequest.realization_rate
  end
end
