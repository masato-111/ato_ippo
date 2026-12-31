class HelpRequestsController < ApplicationController
  allow_unauthenticated_access only: %i[index show]
  before_action :require_student, only: %i[new create]

  def index
    @help_requests = HelpRequest.approved.includes(:user, :proposals).order(created_at: :desc)
    @help_requests = @help_requests.where(category: params[:category]) if params[:category].present?
  end

  def show
    @help_request = HelpRequest.approved.or(HelpRequest.where(user: Current.user)).find(params[:id])
    @owner = Current.user.present? && @help_request.user == Current.user
    @proposals = @help_request.proposals.approved.includes(:provider)
    @matches = @help_request.matching_opportunities.limit(5)
  end

  def new
    @help_request = HelpRequest.new(category: params[:category], barriers: Barrier.clean(params[:barriers]))
  end

  def create
    @help_request = Current.user.help_requests.new(help_request_params)
    if @help_request.save
      redirect_to @help_request, notice: "いちについて！リクエストを受け付けました。運営の確認後に公開されます。"
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def help_request_params
      params.expect(help_request: [ :title, :body, :category, barriers: [] ])
    end
end
